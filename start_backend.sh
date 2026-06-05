#!/bin/bash
cd "$(dirname "$0")/backend"

# Copy .env.example to .env if not present
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env — add your GROQ_API_KEY to backend/.env"
fi

pip3 install fastapi uvicorn sqlalchemy "python-jose[cryptography]" bcrypt python-multipart httpx python-dotenv -q

python3 -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
