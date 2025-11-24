from fastapi import APIRouter, WebSocket, WebSocketDisconnect, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from uuid import UUID
import json

from app.core.database import get_db
from app.services.websocket_manager import manager
from app.services.game_service import GameService

router = APIRouter()


@router.websocket("/ws/game/{game_id}")
async def game_websocket(
    websocket: WebSocket,
    game_id: str,
    player_id: str = Query(...),
    db: AsyncSession = Depends(get_db)
):
    """WebSocket endpoint for real-time game updates"""
    
    await manager.connect(websocket, game_id, player_id)
    game_service = GameService(db)
    
    try:
        # Send initial game state
        game = await game_service.get_game(UUID(game_id))
        if game:
            players = await game_service.get_players(UUID(game_id))
            await websocket.send_json({
                "type": "initial_state",
                "game": {
                    "id": str(game.id),
                    "status": game.status,
                    "current_player_index": game.current_player_index,
                    "dice_value": game.dice_value,
                    "round": game.round
                },
                "players": [
                    {
                        "id": str(p.id),
                        "name": p.name,
                        "position": p.position,
                        "health": p.health,
                        "score": p.score,
                        "is_turn": p.is_turn
                    }
                    for p in players
                ]
            })
        
        # Listen for messages
        while True:
            data = await websocket.receive_json()
            message_type = data.get("type")
            
            if message_type == "ping":
                await websocket.send_json({"type": "pong"})
            
            elif message_type == "chat":
                # Broadcast chat message
                await manager.broadcast(
                    game_id,
                    {
                        "type": "chat",
                        "player_id": player_id,
                        "message": data.get("message")
                    }
                )
            
            elif message_type == "dice_roll":
                # Handle dice roll through WebSocket
                try:
                    result = await game_service.roll_dice(
                        UUID(game_id),
                        UUID(player_id)
                    )
                    await manager.notify_dice_roll(
                        game_id,
                        player_id,
                        result["dice_value"]
                    )
                except Exception as e:
                    await websocket.send_json({
                        "type": "error",
                        "message": str(e)
                    })
            
            elif message_type == "move":
                # Handle player move
                try:
                    new_position = data.get("new_position")
                    player = await game_service.move_player(
                        UUID(game_id),
                        UUID(player_id),
                        new_position
                    )
                    
                    await manager.notify_player_moved(
                        game_id,
                        player_id,
                        data.get("from_position", 0),
                        player.position
                    )
                    
                    # Check if game ended
                    if player.position >= 100:
                        await manager.notify_game_end(
                            game_id,
                            player_id,
                            player.name
                        )
                
                except Exception as e:
                    await websocket.send_json({
                        "type": "error",
                        "message": str(e)
                    })
            
            elif message_type == "next_turn":
                # Move to next turn
                try:
                    game = await game_service.next_turn(UUID(game_id))
                    current_player = game.players[game.current_player_index]
                    
                    await manager.notify_turn_change(
                        game_id,
                        str(current_player.id),
                        current_player.name
                    )
                
                except Exception as e:
                    await websocket.send_json({
                        "type": "error",
                        "message": str(e)
                    })
    
    except WebSocketDisconnect:
        manager.disconnect(game_id, player_id)
        await manager.notify_player_disconnected(game_id, player_id)
    
    except Exception as e:
        print(f"WebSocket error: {e}")
        manager.disconnect(game_id, player_id)


@router.websocket("/ws/lobby")
async def lobby_websocket(websocket: WebSocket):
    """WebSocket endpoint for game lobby (finding games)"""
    await websocket.accept()
    
    try:
        while True:
            data = await websocket.receive_json()
            # Handle lobby messages (list games, search, etc.)
            
            if data.get("type") == "list_games":
                # Send available games
                await websocket.send_json({
                    "type": "games_list",
                    "games": []  # Fetch from database
                })
    
    except WebSocketDisconnect:
        pass