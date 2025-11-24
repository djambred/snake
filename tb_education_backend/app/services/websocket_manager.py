from typing import Dict, List, Set
from fastapi import WebSocket
from uuid import UUID
import json
import asyncio


class ConnectionManager:
    """Manage WebSocket connections for multiplayer games"""
    
    def __init__(self):
        # Store active connections: {game_id: {player_id: WebSocket}}
        self.active_connections: Dict[str, Dict[str, WebSocket]] = {}
        # Store game rooms: {game_id: Set[player_id]}
        self.game_rooms: Dict[str, Set[str]] = {}
    
    async def connect(self, websocket: WebSocket, game_id: str, player_id: str):
        """Connect a player to a game room"""
        await websocket.accept()
        
        # Initialize game room if doesn't exist
        if game_id not in self.active_connections:
            self.active_connections[game_id] = {}
            self.game_rooms[game_id] = set()
        
        # Add connection
        self.active_connections[game_id][player_id] = websocket
        self.game_rooms[game_id].add(player_id)
        
        # Notify others
        await self.broadcast(
            game_id,
            {
                "type": "player_joined",
                "player_id": player_id,
                "players_count": len(self.game_rooms[game_id])
            },
            exclude_player=player_id
        )
    
    def disconnect(self, game_id: str, player_id: str):
        """Disconnect a player from game room"""
        if game_id in self.active_connections:
            if player_id in self.active_connections[game_id]:
                del self.active_connections[game_id][player_id]
            
            if player_id in self.game_rooms[game_id]:
                self.game_rooms[game_id].remove(player_id)
            
            # Clean up empty rooms
            if not self.active_connections[game_id]:
                del self.active_connections[game_id]
                del self.game_rooms[game_id]
    
    async def send_personal_message(self, message: dict, game_id: str, player_id: str):
        """Send message to specific player"""
        if game_id in self.active_connections:
            if player_id in self.active_connections[game_id]:
                websocket = self.active_connections[game_id][player_id]
                await websocket.send_json(message)
    
    async def broadcast(self, game_id: str, message: dict, exclude_player: str = None):
        """Broadcast message to all players in a game"""
        if game_id not in self.active_connections:
            return
        
        disconnected = []
        
        for player_id, websocket in self.active_connections[game_id].items():
            if exclude_player and player_id == exclude_player:
                continue
            
            try:
                await websocket.send_json(message)
            except Exception as e:
                print(f"Error sending to {player_id}: {e}")
                disconnected.append(player_id)
        
        # Clean up disconnected players
        for player_id in disconnected:
            self.disconnect(game_id, player_id)
    
    async def notify_game_update(self, game_id: str, game_state: dict):
        """Notify all players of game state update"""
        await self.broadcast(
            game_id,
            {
                "type": "game_state_update",
                "game_state": game_state
            }
        )
    
    async def notify_turn_change(self, game_id: str, player_id: str, player_name: str):
        """Notify players of turn change"""
        await self.broadcast(
            game_id,
            {
                "type": "turn_changed",
                "current_player_id": player_id,
                "current_player_name": player_name
            }
        )
    
    async def notify_dice_roll(self, game_id: str, player_id: str, dice_value: int):
        """Notify players of dice roll"""
        await self.broadcast(
            game_id,
            {
                "type": "dice_rolled",
                "player_id": player_id,
                "dice_value": dice_value
            }
        )
    
    async def notify_player_moved(
        self,
        game_id: str,
        player_id: str,
        from_position: int,
        to_position: int
    ):
        """Notify players of player movement"""
        await self.broadcast(
            game_id,
            {
                "type": "player_moved",
                "player_id": player_id,
                "from_position": from_position,
                "to_position": to_position
            }
        )
    
    async def notify_question(self, game_id: str, question_data: dict):
        """Notify players of new question"""
        await self.broadcast(
            game_id,
            {
                "type": "question_asked",
                "question": question_data
            }
        )
    
    async def notify_answer(
        self,
        game_id: str,
        player_id: str,
        is_correct: bool,
        points_earned: int
    ):
        """Notify players of answer result"""
        await self.broadcast(
            game_id,
            {
                "type": "answer_submitted",
                "player_id": player_id,
                "is_correct": is_correct,
                "points_earned": points_earned
            }
        )
    
    async def notify_game_end(self, game_id: str, winner_id: str, winner_name: str):
        """Notify players that game has ended"""
        await self.broadcast(
            game_id,
            {
                "type": "game_ended",
                "winner_id": winner_id,
                "winner_name": winner_name
            }
        )
    
    async def notify_player_disconnected(self, game_id: str, player_id: str):
        """Notify players that someone disconnected"""
        await self.broadcast(
            game_id,
            {
                "type": "player_disconnected",
                "player_id": player_id
            },
            exclude_player=player_id
        )
    
    def get_players_count(self, game_id: str) -> int:
        """Get number of connected players in a game"""
        if game_id in self.game_rooms:
            return len(self.game_rooms[game_id])
        return 0
    
    def is_player_connected(self, game_id: str, player_id: str) -> bool:
        """Check if player is connected"""
        if game_id in self.game_rooms:
            return player_id in self.game_rooms[game_id]
        return False


# Global connection manager instance
manager = ConnectionManager()