#!/bin/bash
cd "$(dirname "$0")/backend"

# Copy .env.example to .env if not present
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env — add your GROQ_API_KEY to backend/.env"
fi

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
  echo "Creating Python virtual environment (venv)..."
  python3 -m venv venv
fi

# Activate virtual environment
source venv/bin/activate

# Install dependencies inside the virtual environment
echo "Installing/updating dependencies..."
pip install -r requirements.txt -q

# Run backend
python3 -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
