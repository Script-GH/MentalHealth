from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from datetime import date, timedelta
from collections import Counter
from database import get_db
from models import User, CheckIn
from deps import get_current_user

router = APIRouter(prefix="/analytics", tags=["analytics"])


def _streak(check_ins):
    if not check_ins:
        return 0
    days = sorted({ci.created_at.date() for ci in check_ins}, reverse=True)
    streak, today = 0, date.today()
    for i, d in enumerate(days):
        if d == today - timedelta(days=i):
            streak += 1
        else:
            break
    return streak


@router.get("/summary")
def summary(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    cis = db.query(CheckIn).filter(CheckIn.user_id == user.id).order_by(CheckIn.created_at.desc()).all()
    if not cis:
        return {
            "avg_mood": 0, "avg_energy": 0, "avg_stress": 0,
            "total_check_ins": 0, "streak": 0,
            "weekly_moods": [0]*7, "top_tags": [], "mood_trend": "stable",
        }
    n = len(cis)
    avg_mood   = round(sum(c.mood for c in cis) / n, 1)
    avg_energy = round(sum(c.energy for c in cis) / n, 1)
    avg_stress = round(sum(c.stress for c in cis) / n, 1)

    weekly: list = []
    for i in range(6, -1, -1):
        day = date.today() - timedelta(days=i)
        day_cis = [c for c in cis if c.created_at.date() == day]
        weekly.append(round(sum(c.mood for c in day_cis) / len(day_cis)) if day_cis else 0)

    all_tags = []
    for c in cis:
        all_tags.extend([t.strip() for t in c.tags.split(",") if t.strip()])
    top_tags = [tag for tag, _ in Counter(all_tags).most_common(5)]

    recent = [c.mood for c in cis if c.created_at.date() >= date.today() - timedelta(days=7)]
    prev   = [c.mood for c in cis if date.today() - timedelta(days=14) <= c.created_at.date() < date.today() - timedelta(days=7)]
    if recent and prev:
        diff  = sum(recent)/len(recent) - sum(prev)/len(prev)
        trend = "improving" if diff > 0.3 else "declining" if diff < -0.3 else "stable"
    else:
        trend = "stable"

    return {
        "avg_mood": avg_mood, "avg_energy": avg_energy, "avg_stress": avg_stress,
        "total_check_ins": n, "streak": _streak(cis),
        "weekly_moods": weekly, "top_tags": top_tags, "mood_trend": trend,
    }


@router.get("/insights")
def insights(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Return which tags correlate with higher vs lower moods."""
    cis = db.query(CheckIn).filter(CheckIn.user_id == user.id).all()
    tag_moods: dict = {}
    for c in cis:
        for tag in [t.strip() for t in c.tags.split(",") if t.strip()]:
            tag_moods.setdefault(tag, []).append(c.mood)

    if not tag_moods:
        return {"lifts_you": [], "weighs_on_you": []}

    overall_avg = sum(c.mood for c in cis) / len(cis) if cis else 3

    lifts, weighs = [], []
    for tag, moods in tag_moods.items():
        if len(moods) < 2:
            continue
        avg = sum(moods) / len(moods)
        if avg >= overall_avg + 0.4:
            lifts.append({"tag": tag, "avg_mood": round(avg, 1), "count": len(moods)})
        elif avg <= overall_avg - 0.4:
            weighs.append({"tag": tag, "avg_mood": round(avg, 1), "count": len(moods)})

    lifts.sort(key=lambda x: -x["avg_mood"])
    weighs.sort(key=lambda x: x["avg_mood"])
    return {"lifts_you": lifts[:4], "weighs_on_you": weighs[:4]}


@router.get("/history")
def history(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    cis = (
        db.query(CheckIn)
        .filter(CheckIn.user_id == user.id)
        .order_by(CheckIn.created_at.desc())
        .limit(30)
        .all()
    )
    return {
        "check_ins": [
            {
                "id": c.id, "mood": c.mood, "energy": c.energy, "stress": c.stress,
                "tags": c.tags, "notes": c.notes, "ai_reflection": c.ai_reflection,
                "created_at": c.created_at.isoformat(),
            }
            for c in cis
        ]
    }
