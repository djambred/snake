from fastapi import APIRouter

from app.api.v1.endpoints import auth, users, games, education, leaderboard

api_router = APIRouter()

# Include all endpoint routers
api_router.include_router(
    auth.router,
    prefix="/auth",
    tags=["Authentication"]
)

api_router.include_router(
    users.router,
    prefix="/users",
    tags=["Users"]
)

api_router.include_router(
    games.router,
    prefix="/games",
    tags=["Games"]
)

api_router.include_router(
    education.router,
    prefix="/education",
    tags=["TB Education"]
)

api_router.include_router(
    leaderboard.router,
    prefix="/leaderboard",
    tags=["Leaderboard"]
)