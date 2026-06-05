from sqlalchemy import Column, Integer, String, Float, Boolean, DateTime, Text, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime
from database import Base


# ── SQLAlchemy ORM models ──────────────────────────────────────

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    email = Column(String, unique=True, index=True, nullable=False)
    password_hash = Column(String, nullable=False)
    onboarding_complete = Column(Boolean, default=False)
    created_at = Column(DateTime, server_default=func.now())
    check_ins = relationship("CheckIn", back_populates="user", cascade="all, delete")
    chat_messages = relationship("ChatMessage", back_populates="user", cascade="all, delete")
    questionnaire_responses = relationship("QuestionnaireResponse", back_populates="user", cascade="all, delete")


class CheckIn(Base):
    __tablename__ = "check_ins"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    mood = Column(Integer, nullable=False)           # 1–5
    energy = Column(Integer, nullable=False)          # 1–10
    stress = Column(Integer, nullable=False)          # 1–5
    tags = Column(String, default="")                 # comma-separated
    notes = Column(Text, default="")
    ai_reflection = Column(Text, default="")
    created_at = Column(DateTime, server_default=func.now())
    user = relationship("User", back_populates="check_ins")


class ChatMessage(Base):
    __tablename__ = "chat_messages"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    role = Column(String, nullable=False)             # "user" | "assistant"
    content = Column(Text, nullable=False)
    created_at = Column(DateTime, server_default=func.now())
    user = relationship("User", back_populates="chat_messages")


class QuestionnaireResponse(Base):
    __tablename__ = "questionnaire_responses"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    question_key = Column(String, nullable=False)
    answer = Column(Text, nullable=False)
    created_at = Column(DateTime, server_default=func.now())
    user = relationship("User", back_populates="questionnaire_responses")


# ── Pydantic schemas ───────────────────────────────────────────

class UserCreate(BaseModel):
    name: str
    email: str
    password: str

class UserLogin(BaseModel):
    email: str
    password: str

class UserOut(BaseModel):
    id: int
    name: str
    email: str
    onboarding_complete: bool
    created_at: datetime
    class Config:
        from_attributes = True

class Token(BaseModel):
    access_token: str
    token_type: str
    user: UserOut

class CheckInCreate(BaseModel):
    mood: int
    energy: int
    stress: int
    tags: List[str] = []
    notes: str = ""

class CheckInOut(BaseModel):
    id: int
    mood: int
    energy: int
    stress: int
    tags: str
    notes: str
    ai_reflection: str
    created_at: datetime
    class Config:
        from_attributes = True

class ChatMessageCreate(BaseModel):
    content: str

class ChatMessageOut(BaseModel):
    id: int
    role: str
    content: str
    created_at: datetime
    class Config:
        from_attributes = True

class QuestionnaireSubmit(BaseModel):
    responses: dict  # { question_key: answer }

class AnalyticsSummary(BaseModel):
    avg_mood: float
    avg_energy: float
    avg_stress: float
    total_check_ins: int
    streak: int
    weekly_moods: List[int]
    top_tags: List[str]
    mood_trend: str  # "improving" | "stable" | "declining"
