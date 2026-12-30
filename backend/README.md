# WeeklyByte FastAPI Backend

Python FastAPI backend for the WeeklyByte (`RainWater Calculator`) Flutter app.

## Setup (Windows PowerShell)

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

## Run

```powershell
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- OpenAPI docs: `http://127.0.0.1:8000/docs`
- Health check: `http://127.0.0.1:8000/health`
- Android emulator base URL: `http://10.0.2.2:8000`

## Test

```powershell
pytest
```
