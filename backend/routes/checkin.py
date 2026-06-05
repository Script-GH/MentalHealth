from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
import httpx, os

from database import get_db
from models import User, CheckIn, CheckInCreate
from deps import get_current_user

router = APIRouter(prefix="/checkin", tags=["checkin"])

GROQ_API_KEY = os.getenv("GROQ_API_KEY", "YOUR_GROQ_API_KEY_HERE")
GROQ_MODEL   = "llama3-8b-8192"
GROQ_URL     = "https://api.groq.com/openai/v1/chat/completions"
MOOD_LABELS  = {1: "rough", 2: "low", 3: "okay", 4: "good", 5: "great"}


async def _generate_reflection(name: str, mood: int, energy: int, stress: int, tags: list, notes: str) -> str:
    tag_str = ", ".join(tags) if tags else "nothing specific"
    prompt  = (
        f"{name} is feeling {MOOD_LABELS.get(mood,'?')} (mood {mood}/5), "
        f"energy {energy}/10, stress {stress}/5. Tags: {tag_str}. Notes: \"{notes or 'none'}\"."
    )
    try:
        async with httpx.AsyncClient(timeout=15) as client:
            resp = await client.post(
                GROQ_URL,
                headers={"Authorization": f"Bearer {GROQ_API_KEY}", "Content-Type": "application/json"},
                json={
                    "model": GROQ_MODEL,
                    "messages": [
                        {"role": "system", "content": "Write one brief empathetic reflection (1–2 sentences) for a wellness check-in. Acknowledge what was shared. No generic advice."},
                        {"role": "user", "content": prompt},
                    ],
                    "temperature": 0.7,
                    "max_tokens": 80,
                },
            )
        resp.raise_for_status()
        return resp.json()["choices"][0]["message"]["content"].strip()
    except Exception:
        return "Thank you for checking in today — every check-in is a step forward."


@router.post("")
async def create_checkin(data: CheckInCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    if not (1 <= data.mood <= 5):
        raise HTTPException(400, "mood must be 1–5")
    if not (1 <= data.energy <= 10):
        raise HTTPException(400, "energy must be 1–10")
    if not (1 <= data.stress <= 5):
        raise HTTPException(400, "stress must be 1–5")

    reflection = await _generate_reflection(user.name, data.mood, data.energy, data.stress, data.tags, data.notes)

    ci = CheckIn(
        user_id=user.id,
        mood=data.mood,
        energy=data.energy,
        stress=data.stress,
        tags=",".join(data.tags),
        notes=data.notes,
        ai_reflection=reflection,
    )
    db.add(ci)
    db.commit()
    db.refresh(ci)
    return {
        "id": ci.id, "mood": ci.mood, "energy": ci.energy, "stress": ci.stress,
        "tags": ci.tags, "notes": ci.notes, "ai_reflection": ci.ai_reflection,
        "created_at": ci.created_at.isoformat(),
    }
