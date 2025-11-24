from sqlalchemy import Column, String, Integer, JSON, Boolean, Text, ARRAY
from sqlalchemy.orm import relationship

from app.models.base import BaseModel


class TBQuestion(BaseModel):
    __tablename__ = "tb_questions"
    
    # Question Content
    question_text = Column(Text, nullable=False)
    question_type = Column(String, nullable=False)  # multiple_choice, true_false, fill_blank
    category = Column(String, nullable=False)  # symptoms, prevention, treatment, transmission, general
    difficulty = Column(String, nullable=False)  # easy, medium, hard
    
    # Options & Answer
    options = Column(ARRAY(String), nullable=False)
    correct_answer = Column(String, nullable=False)
    correct_option_index = Column(Integer, nullable=True)
    
    # Additional Info
    explanation = Column(Text, nullable=True)
    explanation_url = Column(String, nullable=True)
    image_url = Column(String, nullable=True)
    
    # Scoring
    points = Column(Integer, default=10)
    time_limit = Column(Integer, default=30)  # in seconds
    
    # Metadata
    tags = Column(ARRAY(String), nullable=True)
    source_reference = Column(String, nullable=True)
    
    # Statistics
    times_asked = Column(Integer, default=0)
    times_correct = Column(Integer, default=0)
    times_wrong = Column(Integer, default=0)
    
    # Status
    is_active = Column(Boolean, default=True)
    
    def __repr__(self):
        return f"<TBQuestion(id={self.id}, category={self.category}, difficulty={self.difficulty})>"


class TBContent(BaseModel):
    __tablename__ = "tb_contents"
    
    # Content Info
    title = Column(String, nullable=False)
    content_type = Column(String, nullable=False)  # module, article, tip, fact
    category = Column(String, nullable=False)  # overview, symptoms, prevention, treatment, myths
    
    # Content
    content = Column(Text, nullable=False)
    summary = Column(Text, nullable=True)
    
    # Media
    image_url = Column(String, nullable=True)
    video_url = Column(String, nullable=True)
    
    # Metadata
    tags = Column(ARRAY(String), nullable=True)
    difficulty_level = Column(String, default="beginner")  # beginner, intermediate, advanced
    estimated_duration = Column(Integer, nullable=True)  # in minutes
    
    # Ordering
    order_index = Column(Integer, default=0)
    
    # Status
    is_published = Column(Boolean, default=True)
    
    def __repr__(self):
        return f"<TBContent(id={self.id}, title={self.title}, category={self.category})>"


class UserProgress(BaseModel):
    __tablename__ = "user_progress"
    
    # User Reference
    user_id = Column(String, unique=True, nullable=False)
    
    # Module Progress
    completed_modules = Column(ARRAY(String), default=[])
    current_module = Column(String, nullable=True)
    
    # Quiz Progress
    quiz_scores = Column(JSON, default={})
    best_quiz_score = Column(Integer, default=0)
    
    # Achievements
    achievements = Column(ARRAY(String), default=[])
    badges = Column(ARRAY(String), default=[])
    
    # Statistics
    total_learning_time = Column(Integer, default=0)  # in minutes
    modules_completed = Column(Integer, default=0)
    quizzes_taken = Column(Integer, default=0)
    
    # Relationships
    user = relationship("User", back_populates="progress")
    
    def __repr__(self):
        return f"<UserProgress(user_id={self.user_id}, modules_completed={self.modules_completed})>"