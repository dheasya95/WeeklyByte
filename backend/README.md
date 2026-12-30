# WeeklyByte FastAPI Backend

Modular Python FastAPI backend using **SQLAlchemy 2.x**, **Pydantic v2 / pydantic-settings**, and **JWT authentication**.

## Structure

```text
backend/
├── app/
│   ├── core/       # config.py (env settings), database.py (SQLAlchemy), security.py (PBKDF2 + JWT)
│   ├── models/     # ORM models: User, Market, Stall
│   ├── schemas/    # Pydantic schemas: auth, market, stall, calculator
│   ├── services/   # Business logic layer
│   ├── routers/    # HTTP routers: health, auth, markets, stalls, calculator
│   └── main.py     # create_app() factory + CORS + lifespan DB setup
├── tests/          # Pytest suite with isolated in-memory SQLite DB
├── .env.example
└── requirements.txt
```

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

## Endpoints

- `GET /`, `GET /health`
- `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`
- `GET /api/v1/markets` (`?q=`), `GET /api/v1/markets/{id}`, `POST`, `PATCH`, `DELETE` *(auth required for writes)*
- `GET /api/v1/stalls` (`?market_id=`), `POST /api/v1/stalls` *(auth required for writes)*
- `POST /api/v1/calculate`

## Test

```powershell
pytest -v
```
