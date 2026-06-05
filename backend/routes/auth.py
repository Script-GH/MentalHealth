from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
import bcrypt as _bcrypt
from jose import jwt
from datetime import datetime, timedelta
import os

from database import get_db
from models import User, UserCreate, UserLogin, UserOut, Token
from deps import get_current_user

router = APIRouter(prefix="/auth", tags=["auth"])

SECRET_KEY  = os.getenv("SECRET_KEY", "mindful-dev-secret-change-in-prod")
ALGORITHM   = "HS256"
TOKEN_DAYS  = 30


def _hash(password: str) -> str:
    return _bcrypt.hashpw(password.encode(), _bcrypt.gensalt()).decode()


def _verify(password: str, hashed: str) -> bool:
    return _bcrypt.checkpw(password.encode(), hashed.encode())


def create_token(user_id: int) -> str:
    payload = {"sub": str(user_id), "exp": datetime.utcnow() + timedelta(days=TOKEN_DAYS)}
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


@router.post("/register", response_model=Token)
def register(data: UserCreate, db: Session = Depends(get_db)):
    if db.query(User).filter(User.email == data.email).first():
        raise HTTPException(status_code=400, detail="Email already registered")
    user = User(
        name=data.name,
        email=data.email,
        password_hash=_hash(data.password),
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return Token(
        access_token=create_token(user.id),
        token_type="bearer",
        user=UserOut.model_validate(user),
    )


@router.post("/login", response_model=Token)
def login(data: UserLogin, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == data.email).first()
    if not user or not _verify(data.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid credentials")
    return Token(
        access_token=create_token(user.id),
        token_type="bearer",
        user=UserOut.model_validate(user),
    )


@router.get("/me", response_model=UserOut)
def me(user: User = Depends(get_current_user)):
    return user
