from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from typing import List, Optional
from uuid import UUID
import random

from app.core.database import get_db
from app.core.security import get_current_active_user
from app.models.user import User
from app.models.tb_education import TBQuestion, TBContent
from app.schemas.tb_education import (
    TBQuestionResponse, TBQuestionForGame, TBQuestionCreate,
    AnswerQuestionRequest, AnswerQuestionResponse,
    TBContentResponse, TBContentCreate,
    QuizRequest, QuizResponse
)
from app.algorithms.game_algorithm import GameAlgorithm

router = APIRouter()
game_algo = GameAlgorithm()


@router.get("/questions", response_model=List[TBQuestionResponse])
async def get_questions(
    category: Optional[str] = Query(None),
    difficulty: Optional[str] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    """Get TB questions with filters"""
    query = select(TBQuestion).where(TBQuestion.is_active == True)
    
    if category:
        query = query.where(TBQuestion.category == category)
    if difficulty:
        query = query.where(TBQuestion.difficulty == difficulty)
    
    query = query.offset(skip).limit(limit)
    
    result = await db.execute(query)
    questions = result.scalars().all()
    
    return questions


@router.get("/questions/{question_id}", response_model=TBQuestionForGame)
async def get_question(
    question_id: UUID,
    db: AsyncSession = Depends(get_db)
):
    """Get a specific question (without correct answer)"""
    result = await db.execute(
        select(TBQuestion).where(TBQuestion.id == question_id)
    )
    question = result.scalar_one_or_none()
    
    if not question:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Question not found"
        )
    
    return TBQuestionForGame(
        id=question.id,
        question_text=question.question_text,
        question_type=question.question_type,
        category=question.category,
        difficulty=question.difficulty,
        options=question.options,
        explanation_url=question.explanation_url,
        image_url=question.image_url,
        points=question.points,
        time_limit=question.time_limit
    )


@router.post("/questions", response_model=TBQuestionResponse, status_code=status.HTTP_201_CREATED)
async def create_question(
    question_data: TBQuestionCreate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Create a new TB question (admin only)"""
    if not current_user.is_superuser:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to create questions"
        )
    
    question = TBQuestion(**question_data.dict())
    db.add(question)
    await db.commit()
    await db.refresh(question)
    
    return question


@router.post("/questions/{question_id}/answer", response_model=AnswerQuestionResponse)
async def answer_question(
    question_id: UUID,
    answer_data: AnswerQuestionRequest,
    db: AsyncSession = Depends(get_db)
):
    """Submit answer to a question"""
    result = await db.execute(
        select(TBQuestion).where(TBQuestion.id == question_id)
    )
    question = result.scalar_one_or_none()
    
    if not question:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Question not found"
        )
    
    # Check if answer is correct
    is_correct = question.correct_answer.lower().strip() == answer_data.answer.lower().strip()
    
    # Calculate points
    points_earned = 0
    if is_correct:
        points_earned = game_algo.calculate_points(
            is_correct=True,
            difficulty=question.difficulty,
            time_taken=answer_data.time_taken,
            time_limit=question.time_limit
        )
    else:
        points_earned = game_algo.POINTS_WRONG_ANSWER
    
    # Calculate health change
    health_change = game_algo.calculate_health_change(
        is_correct=is_correct,
        difficulty=question.difficulty
    )
    
    # Update question statistics
    question.times_asked += 1
    if is_correct:
        question.times_correct += 1
    else:
        question.times_wrong += 1
    
    await db.commit()
    
    return AnswerQuestionResponse(
        is_correct=is_correct,
        points_earned=points_earned,
        health_change=health_change,
        explanation=question.explanation,
        correct_answer=question.correct_answer
    )


@router.get("/questions/random/{category}", response_model=TBQuestionForGame)
async def get_random_question(
    category: str,
    difficulty: Optional[str] = Query(None),
    db: AsyncSession = Depends(get_db)
):
    """Get a random question from a category"""
    query = select(TBQuestion).where(
        TBQuestion.category == category,
        TBQuestion.is_active == True
    )
    
    if difficulty:
        query = query.where(TBQuestion.difficulty == difficulty)
    
    result = await db.execute(query)
    questions = result.scalars().all()
    
    if not questions:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No questions found for this category"
        )
    
    question = random.choice(questions)
    
    return TBQuestionForGame(
        id=question.id,
        question_text=question.question_text,
        question_type=question.question_type,
        category=question.category,
        difficulty=question.difficulty,
        options=question.options,
        explanation_url=question.explanation_url,
        image_url=question.image_url,
        points=question.points,
        time_limit=question.time_limit
    )


@router.post("/quiz", response_model=QuizResponse)
async def generate_quiz(
    quiz_request: QuizRequest,
    db: AsyncSession = Depends(get_db)
):
    """Generate a quiz with random questions"""
    query = select(TBQuestion).where(TBQuestion.is_active == True)
    
    if quiz_request.category:
        query = query.where(TBQuestion.category == quiz_request.category)
    if quiz_request.difficulty:
        query = query.where(TBQuestion.difficulty == quiz_request.difficulty)
    
    result = await db.execute(query)
    all_questions = result.scalars().all()
    
    if len(all_questions) < quiz_request.num_questions:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Not enough questions available. Found {len(all_questions)}, requested {quiz_request.num_questions}"
        )
    
    # Randomly select questions
    selected_questions = random.sample(all_questions, quiz_request.num_questions)
    
    # Convert to game format (without correct answers)
    quiz_questions = [
        TBQuestionForGame(
            id=q.id,
            question_text=q.question_text,
            question_type=q.question_type,
            category=q.category,
            difficulty=q.difficulty,
            options=q.options,
            explanation_url=q.explanation_url,
            image_url=q.image_url,
            points=q.points,
            time_limit=q.time_limit
        )
        for q in selected_questions
    ]
    
    # Calculate total time limit
    total_time_limit = sum(q.time_limit for q in selected_questions)
    
    # Generate quiz ID (you might want to store this in a separate table)
    quiz_id = UUID(int=random.getrandbits(128))
    
    return QuizResponse(
        quiz_id=quiz_id,
        questions=quiz_questions,
        total_questions=len(quiz_questions),
        time_limit=total_time_limit
    )


@router.get("/content", response_model=List[TBContentResponse])
async def get_tb_content(
    category: Optional[str] = Query(None),
    content_type: Optional[str] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    """Get TB educational content"""
    query = select(TBContent).where(TBContent.is_published == True)
    
    if category:
        query = query.where(TBContent.category == category)
    if content_type:
        query = query.where(TBContent.content_type == content_type)
    
    query = query.order_by(TBContent.order_index).offset(skip).limit(limit)
    
    result = await db.execute(query)
    content = result.scalars().all()
    
    return content


@router.get("/content/{content_id}", response_model=TBContentResponse)
async def get_content_by_id(
    content_id: UUID,
    db: AsyncSession = Depends(get_db)
):
    """Get specific TB content"""
    result = await db.execute(
        select(TBContent).where(TBContent.id == content_id)
    )
    content = result.scalar_one_or_none()
    
    if not content:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Content not found"
        )
    
    return content


@router.post("/content", response_model=TBContentResponse, status_code=status.HTTP_201_CREATED)
async def create_content(
    content_data: TBContentCreate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_active_user)
):
    """Create TB educational content (admin only)"""
    if not current_user.is_superuser:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to create content"
        )
    
    content = TBContent(**content_data.dict())
    db.add(content)
    await db.commit()
    await db.refresh(content)
    
    return content


@router.get("/categories")
async def get_categories(db: AsyncSession = Depends(get_db)):
    """Get all question categories with counts"""
    result = await db.execute(
        select(
            TBQuestion.category,
            func.count(TBQuestion.id).label('count')
        )
        .where(TBQuestion.is_active == True)
        .group_by(TBQuestion.category)
    )
    
    categories = [
        {"category": row[0], "count": row[1]}
        for row in result.all()
    ]
    
    return {"categories": categories}


@router.get("/stats")
async def get_education_stats(db: AsyncSession = Depends(get_db)):
    """Get education statistics"""
    # Total questions
    total_questions_result = await db.execute(
        select(func.count(TBQuestion.id))
        .where(TBQuestion.is_active == True)
    )
    total_questions = total_questions_result.scalar()
    
    # Questions by difficulty
    difficulty_result = await db.execute(
        select(
            TBQuestion.difficulty,
            func.count(TBQuestion.id)
        )
        .where(TBQuestion.is_active == True)
        .group_by(TBQuestion.difficulty)
    )
    
    by_difficulty = {
        row[0]: row[1]
        for row in difficulty_result.all()
    }
    
    # Total content
    total_content_result = await db.execute(
        select(func.count(TBContent.id))
        .where(TBContent.is_published == True)
    )
    total_content = total_content_result.scalar()
    
    return {
        "total_questions": total_questions,
        "questions_by_difficulty": by_difficulty,
        "total_content": total_content
    }