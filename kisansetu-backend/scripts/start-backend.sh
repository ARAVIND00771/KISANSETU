#!/usr/bin/env bash
set -e
# Start backend: creates venv if missing, installs deps and runs uvicorn
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [ ! -d ".venv" ]; then
  python3 -m venv .venv
fi

# shellcheck disable=SC1091
source .venv/bin/activate
python3 -m pip install --upgrade pip
pip install -r requirements.txt

exec uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
