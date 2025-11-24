from typing import List, Optional, Dict, Any
from uuid import UUID
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, and_
from datetime import datetime
import random
import string

from app.models.game import Game, Player, GameEvent
from app.models.user import User
from app.schemas.game import (
    GameCreate, GameUpdate, PlayerCreate, 
    GameResponse, PlayerResponse
)
from app.algorithms.game_algorithm import GameAlgorithm


class GameService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.game_algo = GameAlgorithm()
    
    async def create_game(
        self,
        game_data: GameCreate,
        creator_id: UUID
    ) -> Game:
        """Create a new game"""
        # Generate room code if not provided
        room_code = game_data.room_code or self._generate_room_code()
        
        game = Game(
            game_mode=game_data.game_mode,
            difficulty=game_data.difficulty,
            max_players=game_data.max_players,
            is_public=game_data.is_public,
            room_code=room_code,
            creator_id=creator_id,
            settings=game_data.settings,
        )
        
        self.db.add(game)
        await self.db.commit()
        await self.db.refresh(game)
        
        return game
    
    async def get_game(self, game_id: UUID) -> Optional[Game]:
        """Get game by ID"""
        result = await self.db.execute(
            select(Game).where(Game.id == game_id)
        )
        return result.scalar_one_or_none()
    
    async def get_game_by_room_code(self, room_code: str) -> Optional[Game]:
        """Get game by room code"""
        result = await self.db.execute(
            select(Game).where(Game.room_code == room_code)
        )
        return result.scalar_one_or_none()
    
    async def add_player(
        self,
        game_id: UUID,
        player_data: PlayerCreate
    ) -> Player:
        """Add player to game"""
        game = await self.get_game(game_id)
        if not game:
            raise ValueError("Game not found")
        
        # Check if game is full
        players_count = await self._count_players(game_id)
        if players_count >= game.max_players:
            raise ValueError("Game is full")
        
        player = Player(
            game_id=game_id,
            user_id=player_data.user_id,
            name=player_data.name,
            player_index=players_count,
            is_ai=player_data.is_ai,
        )
        
        self.db.add(player)
        await self.db.commit()
        await self.db.refresh(player)
        
        return player
    
    async def start_game(self, game_id: UUID) -> Game:
        """Start the game"""
        game = await self.get_game(game_id)
        if not game:
            raise ValueError("Game not found")
        
        # Check minimum players
        players_count = await self._count_players(game_id)
        if players_count < 1:
            raise ValueError("Not enough players")
        
        game.status = "in_progress"
        game.started_at = datetime.utcnow()
        
        # Set first player's turn
        players = await self.get_players(game_id)
        if players:
            game.current_player_id = players[0].id
            players[0].is_turn = True
        
        await self.db.commit()
        await self.db.refresh(game)
        
        return game
    
    async def roll_dice(self, game_id: UUID, player_id: UUID) -> Dict[str, Any]:
        """Roll dice for player"""
        game = await self.get_game(game_id)
        player = await self.get_player(player_id)
        
        if not game or not player:
            raise ValueError("Game or player not found")
        
        if not player.is_turn:
            raise ValueError("Not player's turn")
        
        # Roll dice
        dice_value = self.game_algo.roll_dice()
        game.dice_value = dice_value
        
        # Calculate new position
        new_position = self.game_algo.calculate_new_position(
            player.position,
            dice_value
        )
        
        await self.db.commit()
        
        return {
            "dice_value": dice_value,
            "player_id": player_id,
            "new_position": new_position,
        }
    
    async def move_player(
        self,
        game_id: UUID,
        player_id: UUID,
        new_position: int
    ) -> Player:
        """Move player to new position"""
        player = await self.get_player(player_id)
        if not player:
            raise ValueError("Player not found")
        
        old_position = player.position
        player.position = new_position
        player.total_moves += 1
        
        # Check for snake or ladder
        snake_end = self.game_algo.get_snake_end(new_position)
        ladder_end = self.game_algo.get_ladder_end(new_position)
        
        if snake_end:
            player.position = snake_end
            player.snakes_bitten += 1
            player.health = max(0, player.health - 15)
        elif ladder_end:
            player.position = ladder_end
            player.ladders_climbed += 1
            player.health = min(100, player.health + 10)
        
        await self.db.commit()
        await self.db.refresh(player)
        
        # Log event
        await self._log_event(
            game_id,
            player_id,
            "move",
            {
                "from": old_position,
                "to": player.position,
                "dice_value": new_position - old_position
            }
        )
        
        return player
    
    async def next_turn(self, game_id: UUID) -> Game:
        """Move to next player's turn"""
        game = await self.get_game(game_id)
        players = await self.get_players(game_id)
        
        if not game or not players:
            raise ValueError("Game or players not found")
        
        # Reset current player's turn
        for player in players:
            if player.is_turn:
                player.is_turn = False
        
        # Set next player's turn
        game.current_player_index = (game.current_player_index + 1) % len(players)
        next_player = players[game.current_player_index]
        next_player.is_turn = True
        game.current_player_id = next_player.id
        
        # Increment round if back to first player
        if game.current_player_index == 0:
            game.round += 1
        
        await self.db.commit()
        await self.db.refresh(game)
        
        return game
    
    async def end_game(self, game_id: UUID, winner_id: Optional[UUID] = None) -> Game:
        """End the game"""
        game = await self.get_game(game_id)
        if not game:
            raise ValueError("Game not found")
        
        game.status = "completed"
        game.completed_at = datetime.utcnow()
        game.winner_id = winner_id
        
        await self.db.commit()
        await self.db.refresh(game)
        
        # Update user statistics
        await self._update_player_statistics(game_id)
        
        return game
    
    async def get_players(self, game_id: UUID) -> List[Player]:
        """Get all players in game"""
        result = await self.db.execute(
            select(Player).where(Player.game_id == game_id)
            .order_by(Player.player_index)
        )
        return result.scalars().all()
    
    async def get_player(self, player_id: UUID) -> Optional[Player]:
        """Get player by ID"""
        result = await self.db.execute(
            select(Player).where(Player.id == player_id)
        )
        return result.scalar_one_or_none()
    
    async def _count_players(self, game_id: UUID) -> int:
        """Count players in game"""
        result = await self.db.execute(
            select(Player).where(Player.game_id == game_id)
        )
        return len(result.scalars().all())
    
    async def _log_event(
        self,
        game_id: UUID,
        player_id: Optional[UUID],
        event_type: str,
        event_data: Dict[str, Any],
        message: Optional[str] = None
    ):
        """Log game event"""
        event = GameEvent(
            game_id=game_id,
            player_id=player_id,
            event_type=event_type,
            event_data=event_data,
            message=message,
        )
        self.db.add(event)
        await self.db.commit()
    
    def _generate_room_code(self) -> str:
        """Generate random room code"""
        return ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
    
    async def _update_player_statistics(self, game_id: UUID):
        """Update player statistics after game ends"""
        game = await self.get_game(game_id)
        players = await self.get_players(game_id)
        
        for player in players:
            if not player.user_id:
                continue
            
            user_result = await self.db.execute(
                select(User).where(User.id == player.user_id)
            )
            user = user_result.scalar_one_or_none()
            
            if user:
                user.total_games_played += 1
                
                if player.id == game.winner_id:
                    user.total_games_won += 1
                else:
                    user.total_games_lost += 1
                
                user.win_rate = (user.total_games_won / user.total_games_played) * 100
                user.total_score += player.score
                user.highest_score = max(user.highest_score, player.score)
                user.total_questions_answered += (player.correct_answers + player.wrong_answers)
                user.correct_answers += player.correct_answers
                user.wrong_answers += player.wrong_answers
                
                if user.total_questions_answered > 0:
                    user.accuracy_rate = (user.correct_answers / user.total_questions_answered) * 100
        
        await self.db.commit()