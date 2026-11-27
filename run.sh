#!/usr/bin/env bash
# Start Claim Copilot on http://localhost:8000
set -e
cd "$(dirname "$0")"
[ -f .env ] && set -a && . ./.env && set +a
python3 -m pip install -q -r requirements.txt
exec python3 -m uvicorn app.main:app --host 127.0.0.1 --port "${PORT:-8000}"
