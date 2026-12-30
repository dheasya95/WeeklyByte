# WeeklyByte FastAPI Backend

Modular Python FastAPI backend using **PostgreSQL** (`psycopg 3`), **SQLAlchemy 2.x**, **Alembic**, **Pydantic v2**, and **JWT authentication**.

## Database Schema (8 Tables)

- `users` — accounts and authentication
- `markets` — weekly markets
- `categories` — stall & product categories
- `stalls` — market stalls (`market_id`, optional `category_id`, optional `owner_id`)
- `products` — products sold at a stall (`stall_id`, optional `category_id`)
- `favorites` — user-saved markets or stalls (unique per user+market / user+stall)
- `feedback` — 1–5 star ratings and comments on markets or stalls
- `announcements` — market-wide or global announcements

## PostgreSQL Setup

Start PostgreSQL with Docker (or point `DATABASE_URL` in `.env` at your existing instance):

```powershell
cd backend
docker compose up -d
Copy-Item .env.example .env
```

## Alembic Migrations

```powershell
cd backend
.\.venv\Scripts\alembic.exe upgrade head
# Roll back one step:
.\.venv\Scripts\alembic.exe downgrade -1
# Generate a new migration after editing models:
.\.venv\Scripts\alembic.exe revision --autogenerate -m "describe change"
```

## Seed Demonstration Data (Optional)

Inserts clearly labelled `[DEMO]` categories, markets, shops (`DEMO-*` stall numbers), products, and a demonstration notice announcement idempotently:

```powershell
.\.venv\Scripts\python.exe -m app.db.seed_demo
```

## Run

```powershell
.\.venv\Scripts\uvicorn.exe app.main:app --reload --host 0.0.0.0 --port 8000
```

- OpenAPI docs: `http://127.0.0.1:8000/docs`
- Health check: `http://127.0.0.1:8000/health`

## Test

```powershell
.\.venv\Scripts\python.exe -m pytest -v
```
