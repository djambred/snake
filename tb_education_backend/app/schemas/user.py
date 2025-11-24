from pydantic import BaseModel, EmailStr, Field, validator
from typing import Optional
from datetime import datetime
from uuid import UUID


class UserBase(BaseModel):
    email: Optional[EmailStr] = None
    username: Optional[str] = None
    full_name: Optional[str] = None
    avatar_url: Optional[str] = None


class UserCreate(BaseModel):
    email: EmailStr
    username: str = Field(..., min_length=3, max_length=30)
    password: str = Field(..., min_length=6, max_length=50)
    full_name: Optional[str] = None
    
    @validator('username')
    def username_alphanumeric(cls, v):
        assert v.replace('_', '').isalnum(), 'Username must be alphanumeric'
        return v


class UserUpdate(BaseModel):
    email: Optional[EmailStr] = None
    username: Optional[str] = None
    full_name: Optional[str] = None
    avatar_url: Optional[str] = None


class UserInDB(UserBase):
    id: UUID
    is_active: bool
    is_superuser: bool
    is_verified: bool
    total_games_played: int
    total_games_won: int
    total_games_lost: int
    win_rate: float
    total_score: int
    highest_score: int
    total_questions_answered: int
    correct_answers: int
    wrong_answers: int
    accuracy_rate: float
    level: int
    experience_points: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class UserResponse(UserInDB):
    pass


class UserStats(BaseModel):
    total_games_played: int
    total_games_won: int
    total_games_lost: int
    win_rate: float
    total_score: int
    highest_score: int
    accuracy_rate: float
    level: int
    experience_points: int
    
    class Config:
        from_attributes = True


class LeaderboardUser(BaseModel):
    id: UUID
    username: str
    avatar_url: Optional[str]
    total_score: int
    total_games_won: int
    level: int
    
    class Config:
        from_attributes = True