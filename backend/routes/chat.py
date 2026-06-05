from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
import httpx, os

from database import get_db
from models import User, CheckIn, ChatMessage, ChatMessageCreate, QuestionnaireResponse
from deps import get_current_user

router = APIRouter(prefix="/chat", tags=["chat"])

GROQ_API_KEY = os.getenv("GROQ_API_KEY", "YOUR_GROQ_API_KEY_HERE")
GROQ_MODEL   = "llama3-8b-8192"
GROQ_URL     = "https://api.groq.com/openai/v1/chat/completions"

MOOD_LABELS  = {1: "rough", 2: "low", 3: "okay", 4: "good", 5: "great"}


def _build_system_prompt(user: User, db: Session) -> str:
    recent_cis = (
        db.query(CheckIn)
        .filter(CheckIn.user_id == user.id)
        .order_by(CheckIn.created_at.desc())
        .limit(5)
        .all()
    )
    questionnaire = db.query(QuestionnaireResponse).filter(QuestionnaireResponse.user_id == user.id).all()
    q_summary = ", ".join(f"{r.question_key}: {r.answer}" for r in questionnaire) if questionnaire else "not yet completed"

    ci_summary = "\n".join([
        f"- {c.created_at.strftime('%b %d')}: mood={MOOD_LABELS.get(c.mood,'?')}, "
        f"energy={c.energy}/10, stress={c.stress}/5, tags=[{c.tags}]"
        for c in recent_cis
    ]) if recent_cis else "No check-ins yet."

    return f"""You are a warm, empathetic mental wellness companion named Mindful.
You are talking with {user.name}. Speak in a calm, supportive, non-clinical tone.
Never diagnose. If the user seems in crisis, gently suggest professional help.

User's onboarding profile: {q_summary}

Recent check-ins:
{ci_summary}

Keep responses concise (2–4 sentences) unless the user wants to talk more."""


@router.post("/message")
async def send_message(data: ChatMessageCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    db.add(ChatMessage(user_id=user.id, role="user", content=data.content))
    db.commit()

    history = (
        db.query(ChatMessage)
        .filter(ChatMessage.user_id == user.id)
        .order_by(ChatMessage.created_at.desc())
        .limit(20)
        .all()
    )
    history.reverse()
    messages = [{"role": m.role, "content": m.content} for m in history]

    try:
        async with httpx.AsyncClient(timeout=30) as client:
            resp = await client.post(
                GROQ_URL,
                headers={"Authorization": f"Bearer {GROQ_API_KEY}", "Content-Type": "application/json"},
                json={
                    "model": GROQ_MODEL,
                    "messages": [{"role": "system", "content": _build_system_prompt(user, db)}] + messages,
                    "temperature": 0.7,
                    "max_tokens": 300,
                },
            )
        resp.raise_for_status()
        reply = resp.json()["choices"][0]["message"]["content"].strip()
    except httpx.HTTPStatusError as e:
        raise HTTPException(status_code=502, detail=f"LLM error: {e.response.text}")
    except Exception as e:
        raise HTTPException(status_code=502, detail=f"LLM unavailable: {str(e)}")

    db.add(ChatMessage(user_id=user.id, role="assistant", content=reply))
    db.commit()
    return {"role": "assistant", "content": reply}


@router.get("/history")
def get_history(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    messages = (
        db.query(ChatMessage)
        .filter(ChatMessage.user_id == user.id)
        .order_by(ChatMessage.created_at.asc())
        .limit(100)
        .all()
    )
    return {
        "messages": [
            {"id": m.id, "role": m.role, "content": m.content, "created_at": m.created_at.isoformat()}
            for m in messages
        ]
    }
