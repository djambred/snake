from fastapi import APIRouter, Depends, Query, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, desc, func
from typing import List, Optional
from uuid import UUID
from datetime import datetime, timedelta

from app.core.database import get_db
from app.core.security import get_current_active_user
from app.models.user import User
from app.models.game import Game
from app.schemas.user import LeaderboardUser

router = APIRouter()


@router.get("/global", response_model=List[LeaderboardUser])
async def get_global_leaderboard(
    time_period: str = Query("all_time", regex="^(daily|weekly|monthly|all_time)$"),
    limit: int = Query(50, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    """Get global leaderboard"""
    query = select(User).where(User.is_active == True)
    
    # Filter by time period if not all_time
    if time_period != "all_time":
        time_filter = _get_time_filter(time_period)
        # This would require a games_played_at field or similar
        # For now, we'll just order by total_score
        pass
    
    # Order by score
    query = query.order_by(desc(User.total_score)).limit(limit)
    
    result = await db.execute(query)
    users = result.scalars().all()
    
    return [
        LeaderboardUser(
            id=user.id,
            username=user.username,
            avatar_url=user.avatar_url,
            total_score=user.total_score,
            total_games_won=user.total_games_won,
            level=user.level
        )
        for user in users
    ]


@router.get("/by-wins", response_model=List[LeaderboardUser])
async def get_leaderboard_by_wins(
    limit: int = Query(50, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    """Get leaderboard by total wins"""
    result = await db.execute(
        select(User)
        .where(User.is_active == True)
        .order_by(desc(User.total_games_won))
        .limit(limit)
    )
    users = result.scalars().all()
    
    return [
        LeaderboardUser(
            id=user.id,
            username=user.username,
            avatar_url=user.avatar_url,
            total_score=user.total_score,
            total_games_won=user.total_games_won,
            level=user.level
        )
        for user in users
    ]


@router.get("/by-level", response_model=List[LeaderboardUser])
async def get_leaderboard_by_level(
    limit: int = Query(50, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    """Get leaderboard by level"""
    result = await db.execute(
        select(User)
        .where(User.is_active == True)
        .order_by(desc(User.level), desc(User.experience_points))
        .limit(limit)
    )
    users = result.scalars().all()
    
    return [
        LeaderboardUser(
            id=user.id,
            username=user.username,
            avatar_url=user.avatar_url,
            total_score=user.total_score,
            total_games_won=user.total_games_won,
            level=user.level
        )
        for user in users
    ]


@router.get("/rank/{user_id}")
async def get_user_rank(
    user_id: UUID,
    db: AsyncSession = Depends(get_db)
):
    """Get user's rank in leaderboard"""
    # Get user
    user_result = await db.execute(
        select(User).where(User.id == user_id)
    )
    user = user_result.scalar_one_or_none()
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    # Calculate rank by score
    score_rank_result = await db.execute(
        select(func.count(User.id))
        .where(
            User.is_active == True,
            User.total_score > user.total_score
        )
    )
    score_rank = score_rank_result.scalar() + 1
    
    # Calculate rank by wins
    wins_rank_result = await db.execute(
        select(func.count(User.id))
        .where(
            User.is_active == True,
            User.total_games_won > user.total_games_won
        )
    )
    wins_rank = wins_rank_result.scalar() + 1
    
    # Calculate rank by level
    level_rank_result = await db.execute(
        select(func.count(User.id))
        .where(
            User.is_active == True,
            (User.level > user.level) | 
            ((User.level == user.level) & (User.experience_points > user.experience_points))
        )
    )
    level_rank = level_rank_result.scalar() + 1
    
    # Get total users
    total_users_result = await db.execute(
        select(func.count(User.id)).where(User.is_active == True)
    )
    total_users = total_users_result.scalar()
    
    return {
        "user_id": str(user_id),
        "username": user.username,
        "ranks": {
            "by_score": score_rank,
            "by_wins": wins_rank,
            "by_level": level_rank
        },
        "total_users": total_users,
        "percentile": {
            "by_score": round((1 - (score_rank / total_users)) * 100, 2),
            "by_wins": round((1 - (wins_rank / total_users)) * 100, 2),
            "by_level": round((1 - (level_rank / total_users)) * 100, 2)
        }
    }


@router.get("/top-players")
async def get_top_players(
    limit: int = Query(10, ge=1, le=50),
    db: AsyncSession = Depends(get_db)
):
    """Get top players across multiple metrics"""
    # Top by score
    top_score_result = await db.execute(
        select(User)
        .where(User.is_active == True)
        .order_by(desc(User.total_score))
        .limit(limit)
    )
    top_by_score = top_score_result.scalars().all()
    
    # Top by wins
    top_wins_result = await db.execute(
        select(User)
        .where(User.is_active == True)
        .order_by(desc(User.total_games_won))
        .limit(limit)
    )
    top_by_wins = top_wins_result.scalars().all()
    
    # Top by win rate (with minimum 10 games)
    top_winrate_result = await db.execute(
        select(User)
        .where(User.is_active == True, User.total_games_played >= 10)
        .order_by(desc(User.win_rate))
        .limit(limit)
    )
    top_by_winrate = top_winrate_result.scalars().all()
    
    return {
        "top_by_score": [
            {
                "id": str(u.id),
                "username": u.username,
                "avatar_url": u.avatar_url,
                "total_score": u.total_score
            }
            for u in top_by_score
        ],
        "top_by_wins": [
            {
                "id": str(u.id),
                "username": u.username,
                "avatar_url": u.avatar_url,
                "total_games_won": u.total_games_won
            }
            for u in top_by_wins
        ],
        "top_by_winrate": [
            {
                "id": str(u.id),
                "username": u.username,
                "avatar_url": u.avatar_url,
                "win_rate": round(u.win_rate, 2),
                "total_games_played": u.total_games_played
            }
            for u in top_by_winrate
        ]
    }


@router.get("/compare/{user_id1}/{user_id2}")
async def compare_users(
    user_id1: UUID,
    user_id2: UUID,
    db: AsyncSession = Depends(get_db)
):
    """Compare two users' statistics"""
    # Get both users
    result1 = await db.execute(select(User).where(User.id == user_id1))
    user1 = result1.scalar_one_or_none()
    
    result2 = await db.execute(select(User).where(User.id == user_id2))
    user2 = result2.scalar_one_or_none()
    
    if not user1 or not user2:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="One or both users not found"
        )
    
    return {
        "user1": {
            "id": str(user1.id),
            "username": user1.username,
            "stats": {
                "total_score": user1.total_score,
                "total_games_won": user1.total_games_won,
                "win_rate": round(user1.win_rate, 2),
                "level": user1.level,
                "accuracy_rate": round(user1.accuracy_rate, 2)
            }
        },
        "user2": {
            "id": str(user2.id),
            "username": user2.username,
            "stats": {
                "total_score": user2.total_score,
                "total_games_won": user2.total_games_won,
                "win_rate": round(user2.win_rate, 2),
                "level": user2.level,
                "accuracy_rate": round(user2.accuracy_rate, 2)
            }
        },
        "comparison": {
            "score_difference": user1.total_score - user2.total_score,
            "wins_difference": user1.total_games_won - user2.total_games_won,
            "level_difference": user1.level - user2.level
        }
    }


def _get_time_filter(time_period: str) -> datetime:
    """Get datetime filter for time period"""
    now = datetime.utcnow()
    
    if time_period == "daily":
        return now - timedelta(days=1)
    elif time_period == "weekly":
        return now - timedelta(weeks=1)
    elif time_period == "monthly":
        return now - timedelta(days=30)
    else:
        return datetime.min  # all time