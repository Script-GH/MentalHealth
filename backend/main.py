from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware

from database import engine, Base
from routes import auth, questionnaire, analytics, chat, checkin

Base.metadata.create_all(bind=engine)

app = FastAPI(title="Mindful API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(questionnaire.router)
app.include_router(analytics.router)
app.include_router(chat.router)
app.include_router(checkin.router)


@app.get("/health")
def health():
    return {"status": "ok", "service": "Mindful API"}
