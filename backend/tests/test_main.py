from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models.user import User, UserRole


def _create_admin_headers(db: Session) -> dict[str, str]:
    admin = User(
        name="Admin",
        email="admin@weeklybyte.dev",
        hashed_password=hash_password("admin-password-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    db.add(admin)
    db.commit()
    token = create_access_token(subject=admin.email, role=admin.role)
    return {"Authorization": f"Bearer {token}"}


def test_health_check(client: TestClient) -> None:
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "ok"
    assert data["service"] == "WeeklyByte API"


def test_calculate_rainwater(client: TestClient) -> None:
    response = client.post(
        "/api/v1/calculate",
        json={"roof_area_sqm": 100.0, "rainfall_mm": 800.0, "runoff_coefficient": 0.85},
    )
    assert response.status_code == 200
    assert response.json()["harvestable_liters"] == 68000.0


def test_auth_register_login_and_me(client: TestClient) -> None:
    register_resp = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Alex",
            "email": "alex@weeklybyte.dev",
            "password": "strong-password-123",
        },
    )
    assert register_resp.status_code == 201
    token = register_resp.json()["access_token"]
    assert register_resp.json()["user"]["role"] == "customer"
    headers = {"Authorization": f"Bearer {token}"}

    me_response = client.get("/api/v1/auth/me", headers=headers)
    assert me_response.status_code == 200
    assert me_response.json()["email"] == "alex@weeklybyte.dev"
    assert me_response.json()["role"] == "customer"

    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "alex@weeklybyte.dev", "password": "strong-password-123"},
    )
    assert login_response.status_code == 200
    assert "access_token" in login_response.json()

    unauthorized = client.get("/api/v1/auth/me")
    assert unauthorized.status_code == 401


def test_markets_and_stalls_crud(client: TestClient, db_session: Session) -> None:
    admin_headers = _create_admin_headers(db_session)

    create_market = client.post(
        "/api/v1/markets",
        headers=admin_headers,
        json={
            "name": "[DEMO] Central Sunday Market",
            "location": "Sample Downtown Square",
            "day_of_week": "Sunday",
            "stall_count": 3,
        },
    )
    assert create_market.status_code == 201
    market_id = create_market.json()["id"]

    search_resp = client.get("/api/v1/markets", params={"q": "Downtown"})
    assert search_resp.status_code == 200
    assert len(search_resp.json()) == 1

    create_stall = client.post(
        "/api/v1/stalls",
        headers=admin_headers,
        json={
            "market_id": market_id,
            "name": "[DEMO] Harvest Greens Shop",
            "category": "[DEMO] Fresh Produce",
            "number": "DEMO-A01",
        },
    )
    assert create_stall.status_code == 201

    stalls_resp = client.get("/api/v1/stalls", params={"market_id": market_id})
    assert stalls_resp.status_code == 200
    assert len(stalls_resp.json()) == 1
    assert stalls_resp.json()[0]["name"] == "[DEMO] Harvest Greens Shop"
