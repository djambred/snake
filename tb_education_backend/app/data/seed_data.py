import asyncio
import json
from pathlib import Path
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from app.core.database import AsyncSessionLocal
from app.core.security import get_password_hash
from app.models.user import User
from app.models.tb_education import TBQuestion, TBContent


async def seed_users():
    """Seed initial users"""
    async with AsyncSessionLocal() as session:
        # Check if admin exists
        result = await session.execute(
            select(User).where(User.email == "admin@tbgame.com")
        )
        if result.scalar_one_or_none():
            print("Admin user already exists, skipping...")
            return
        
        # Create admin user
        admin = User(
            email="admin@tbgame.com",
            username="admin",
            hashed_password=get_password_hash("admin123"),
            full_name="Admin User",
            is_active=True,
            is_superuser=True,
            is_verified=True,
        )
        session.add(admin)
        
        # Create test users
        test_users = [
            {
                "email": "user1@test.com",
                "username": "player1",
                "password": "password123",
                "full_name": "Test Player 1"
            },
            {
                "email": "user2@test.com",
                "username": "player2",
                "password": "password123",
                "full_name": "Test Player 2"
            },
            {
                "email": "user3@test.com",
                "username": "player3",
                "password": "password123",
                "full_name": "Test Player 3"
            }
        ]
        
        for user_data in test_users:
            user = User(
                email=user_data["email"],
                username=user_data["username"],
                hashed_password=get_password_hash(user_data["password"]),
                full_name=user_data["full_name"],
                is_active=True,
            )
            session.add(user)
        
        await session.commit()
        print("✅ Users seeded successfully!")


async def seed_tb_questions():
    """Seed TB questions from JSON file"""
    async with AsyncSessionLocal() as session:
        # Check if questions already exist
        result = await session.execute(select(TBQuestion))
        if result.scalars().first():
            print("Questions already exist, skipping...")
            return
        
        # Load questions from JSON
        json_path = Path(__file__).parent / "tb_questions.json"
        with open(json_path, 'r') as f:
            questions_data = json.load(f)
        
        # Create questions
        for question_data in questions_data:
            question = TBQuestion(**question_data)
            session.add(question)
        
        await session.commit()
        print(f"✅ {len(questions_data)} TB questions seeded successfully!")


async def seed_tb_content():
    """Seed TB educational content"""
    async with AsyncSessionLocal() as session:
        # Check if content already exists
        result = await session.execute(select(TBContent))
        if result.scalars().first():
            print("Content already exists, skipping...")
            return
        
        content_data = [
            {
                "title": "What is Tuberculosis?",
                "content_type": "article",
                "category": "overview",
                "content": "Tuberculosis (TB) is an infectious disease caused by Mycobacterium tuberculosis bacteria. It primarily affects the lungs but can also affect other parts of the body.",
                "summary": "Introduction to TB and its causes",
                "difficulty_level": "beginner",
                "estimated_duration": 5,
                "order_index": 1,
                "tags": ["basics", "overview", "introduction"]
            },
            {
                "title": "TB Symptoms",
                "content_type": "article",
                "category": "symptoms",
                "content": "Common symptoms include persistent cough lasting more than 3 weeks, coughing up blood, chest pain, weakness, weight loss, fever, and night sweats.",
                "summary": "Recognizing TB symptoms",
                "difficulty_level": "beginner",
                "estimated_duration": 10,
                "order_index": 2,
                "tags": ["symptoms", "recognition", "health"]
            },
            {
                "title": "How TB Spreads",
                "content_type": "article",
                "category": "transmission",
                "content": "TB spreads through the air when a person with active TB coughs, sneezes, or speaks. It does not spread through handshakes, sharing food, or touching surfaces.",
                "summary": "Understanding TB transmission",
                "difficulty_level": "beginner",
                "estimated_duration": 8,
                "order_index": 3,
                "tags": ["transmission", "prevention", "airborne"]
            },
            {
                "title": "TB Prevention",
                "content_type": "article",
                "category": "prevention",
                "content": "Prevention includes BCG vaccination, avoiding close contact with TB patients, ensuring good ventilation, wearing masks when necessary, and maintaining a healthy immune system.",
                "summary": "How to prevent TB infection",
                "difficulty_level": "intermediate",
                "estimated_duration": 12,
                "order_index": 4,
                "tags": ["prevention", "vaccination", "health"]
            },
            {
                "title": "TB Treatment",
                "content_type": "article",
                "category": "treatment",
                "content": "TB is curable with proper treatment. Standard treatment requires 6-9 months of multiple antibiotics. It's crucial to complete the entire treatment course.",
                "summary": "Understanding TB treatment",
                "difficulty_level": "intermediate",
                "estimated_duration": 15,
                "order_index": 5,
                "tags": ["treatment", "medication", "cure"]
            }
        ]
        
        for content in content_data:
            tb_content = TBContent(**content)
            session.add(tb_content)
        
        await session.commit()
        print(f"✅ {len(content_data)} TB content items seeded successfully!")


async def main():
    """Run all seed functions"""
    print("🌱 Starting database seeding...")
    
    try:
        await seed_users()
        await seed_tb_questions()
        await seed_tb_content()
        
        print("\n✅ Database seeding completed successfully!")
        print("\n📝 Default credentials:")
        print("   Admin: admin@tbgame.com / admin123")
        print("   User1: user1@test.com / password123")
        
    except Exception as e:
        print(f"\n❌ Error during seeding: {e}")
        raise


if __name__ == "__main__":
    asyncio.run(main())