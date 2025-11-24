from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List, Optional
from uuid import UUID

from app.core.database import get_db
from app.core.security import get_current_active_user
from app.models.user import User
from app.models.game import Game, Player
from app.schemas.game import (
    GameCreate, GameResponse, GameStateResponse,
    JoinGameRequest, DiceRollResponse, MovePlayerRequest,
    PlayerCreate, GameSummary
)
from app.services.game_service import GameService

router = APIRouter()


@router.post("/create", response_model=GameResponse, status_code=status.HTTP_201_CREATED)
async def create_game(
    game_data: GameCreate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Create a new game"""
    game_service = GameService(db)
    
    try:
        game = await game_service.create_game(game_data, current_user.id)
        
        # Add creator as first player if not AI only game
        if game_data.game_mode != "ai":
            player_data = PlayerCreate(
                name=current_user.username,
                player_index=0,
                user_id=current_user.id,
                is_ai=False
            )
            await game_service.add_player(game.id, player_data)
        
        # Refresh to get players
        await db.refresh(game)
        
        return game
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.get("/{game_id}", response_model=GameResponse)
async def get_game(
    game_id: UUID,
    db: AsyncSession = Depends(get_db)
):
    """Get game by ID"""
    game_service = GameService(db)
    game = await game_service.get_game(game_id)
    
    if not game:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Game not found"
        )
    
    return game


@router.post("/{game_id}/join", response_model=GameResponse)
async def join_game(
    game_id: UUID,
    join_data: JoinGameRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Join an existing game"""
    game_service = GameService(db)
    
    try:
        # Get game
        game = await game_service.get_game(game_id)
        if not game:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Game not found"
            )
        
        # Check if game is joinable
        if game.status != "waiting":
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Game has already started"
            )
        
        # Add player
        player_data = PlayerCreate(
            name=join_data.player_name or current_user.username,
            player_index=0,  # Will be set by service
            user_id=current_user.id,
            is_ai=False
        )
        
        await game_service.add_player(game_id, player_data)
        await db.refresh(game)
        
        return game
        
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{game_id}/start", response_model=GameResponse)
async def start_game(
    game_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Start the game"""
    game_service = GameService(db)
    
    try:
        game = await game_service.get_game(game_id)
        
        if not game:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Game not found"
            )
        
        # Check if user is creator
        if str(game.creator_id) != str(current_user.id):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Only game creator can start the game"
            )
        
        game = await game_service.start_game(game_id)
        return game
        
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{game_id}/roll", response_model=DiceRollResponse)
async def roll_dice(
    game_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Roll dice"""
    game_service = GameService(db)
    
    try:
        # Get current player
        game = await game_service.get_game(game_id)
        if not game:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Game not found"
            )
        
        # Find player
        players = await game_service.get_players(game_id)
        current_player = next(
            (p for p in players if str(p.user_id) == str(current_user.id)),
            None
        )
        
        if not current_player:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You are not in this game"
            )
        
        result = await game_service.roll_dice(game_id, current_player.id)
        
        return DiceRollResponse(
            dice_value=result["dice_value"],
            player_id=result["player_id"],
            new_position=result["new_position"]
        )
        
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{game_id}/move")
async def move_player(
    game_id: UUID,
    move_data: MovePlayerRequest,
    db: AsyncSession = Depends(get_db)
):
    """Move player to new position"""
    game_service = GameService(db)
    
    try:
        player = await game_service.move_player(
            game_id,
            move_data.player_id,
            move_data.new_position
        )
        
        # Check if won
        if player.position >= 100:
            await game_service.end_game(game_id, player.id)
            return {
                "message": "Game completed",
                "winner": player.name,
                "player": player
            }
        
        return {"message": "Player moved", "player": player}
        
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{game_id}/next-turn", response_model=GameResponse)
async def next_turn(
    game_id: UUID,
    db: AsyncSession = Depends(get_db)
):
    """Move to next player's turn"""
    game_service = GameService(db)
    
    try:
        game = await game_service.next_turn(game_id)
        return game
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{game_id}/end", response_model=GameResponse)
async def end_game(
    game_id: UUID,
    winner_id: Optional[UUID] = None,
    db: AsyncSession = Depends(get_db)
):
    """End the game"""
    game_service = GameService(db)
    
    try:
        game = await game_service.end_game(game_id, winner_id)
        return game
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.get("/", response_model=List[GameResponse])
async def list_games(
    status: Optional[str] = Query(None),
    game_mode: Optional[str] = Query(None),
    is_public: Optional[bool] = Query(True),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    """List games with filters"""
    query = select(Game)
    
    if status:
        query = query.where(Game.status == status)
    if game_mode:
        query = query.where(Game.game_mode == game_mode)
    if is_public is not None:
        query = query.where(Game.is_public == is_public)
    
    query = query.offset(skip).limit(limit)
    
    result = await db.execute(query)
    games = result.scalars().all()
    
    return games


@router.get("/room/{room_code}", response_model=GameResponse)
async def get_game_by_room_code(
    room_code: str,
    db: AsyncSession = Depends(get_db)
):
    """Get game by room code"""
    game_service = GameService(db)
    game = await game_service.get_game_by_room_code(room_code)
    
    if not game:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Game not found"
        )
    
    return game


@router.get("/{game_id}/state", response_model=GameStateResponse)
async def get_game_state(
    game_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Get current game state"""
    game_service = GameService(db)
    
    game = await game_service.get_game(game_id)
    if not game:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Game not found"
        )
    
    players = await game_service.get_players(game_id)
    current_player = next(
        (p for p in players if p.is_turn),
        None
    )
    
    # Check if it's user's turn
    is_my_turn = False
    if current_player:
        is_my_turn = str(current_player.user_id) == str(current_user.id)
    
    return GameStateResponse(
        game=game,
        current_player=current_player,
        is_my_turn=is_my_turn
    )