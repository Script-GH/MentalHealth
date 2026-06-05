from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from database import get_db
from models import User, QuestionnaireResponse, QuestionnaireSubmit
from deps import get_current_user

router = APIRouter(prefix="/questionnaire", tags=["questionnaire"])

QUESTIONS = [
    {"key": "sleep_quality",    "text": "How well have you been sleeping lately?",
     "type": "scale", "min": 1, "max": 5,
     "labels": ["Very poor", "Poor", "Okay", "Good", "Excellent"]},
    {"key": "stress_level",     "text": "How stressed do you feel on a typical day?",
     "type": "scale", "min": 1, "max": 5,
     "labels": ["Not at all", "A little", "Moderate", "Quite a bit", "Extremely"]},
    {"key": "social_connection","text": "How connected do you feel to people around you?",
     "type": "scale", "min": 1, "max": 5,
     "labels": ["Very isolated", "Mostly alone", "Neutral", "Connected", "Very connected"]},
    {"key": "energy_level",     "text": "How would you rate your energy lately?",
     "type": "scale", "min": 1, "max": 5,
     "labels": ["Exhausted", "Low", "Moderate", "Good", "Energised"]},
    {"key": "life_challenges",  "text": "Which areas feel most challenging right now?",
     "type": "multi",
     "options": ["Work / School", "Relationships", "Health", "Finances", "Family", "Personal growth", "Nothing specific"]},
    {"key": "goals",            "text": "What do you hope to get from Mindful?",
     "type": "multi",
     "options": ["Manage stress", "Track my mood", "Build healthy habits", "Understand my triggers", "Feel less alone"]},
    {"key": "activity_level",   "text": "How physically active are you most days?",
     "type": "scale", "min": 1, "max": 5,
     "labels": ["Sedentary", "Light", "Moderate", "Active", "Very active"]},
]


@router.get("/questions")
def get_questions():
    return {"questions": QUESTIONS}


@router.post("/submit")
def submit(data: QuestionnaireSubmit, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    for key, answer in data.responses.items():
        val = answer if isinstance(answer, str) else str(answer)
        db.add(QuestionnaireResponse(user_id=user.id, question_key=key, answer=val))
    user.onboarding_complete = True
    db.commit()
    return {"message": "Questionnaire saved", "onboarding_complete": True}


@router.get("/status")
def status(user: User = Depends(get_current_user)):
    return {"onboarding_complete": user.onboarding_complete}
