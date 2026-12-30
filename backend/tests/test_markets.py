from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models.user import User, UserRole


def _admin_headers(db: Session) -> dict[str, str]:
    admin = User(
        name="Market Admin",
        email="market-admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    db.add(admin)
    db.commit()
    return {"Authorization": f"Bearer {create_access_token(admin.email, role=admin.role)}"}


def test_market_filtering_address_and_schedule(
    client: TestClient,
    db_session: Session,
) -> None:
    headers = _admin_headers(db_session)

    m1 = client.post(
        "/api/v1/markets",
        headers=headers,
        json={
            "name": "[DEMO] Central Sunday Market",
            "location": "Sample Square",
            "address": "100 Demo Plaza",
            "city": "DemoCity",
            "state": "DemoState",
            "postal_code": "10001",
            "day_of_week": "Sunday",
            "operating_days": "Saturday,Sunday",
            "opening_time": "07:00",
            "closing_time": "14:00",
            "stall_count": 30,
            "is_open": True,
        },
    )
    assert m1.status_code == 201
    m1_id = m1.json()["id"]

    m2 = client.post(
        "/api/v1/markets",
        headers=headers,
        json={
            "name": "[DEMO] Harbor Night Market",
            "location": "Sample Pier",
            "address": "200 Demo Pier",
            "city": "PortDemo",
            "state": "DemoState",
            "postal_code": "20002",
            "day_of_week": "Friday",
            "operating_days": "Friday",
            "opening_time": "17:00",
            "closing_time": "22:00",
            "stall_count": 12,
            "is_open": False,
        },
    )
    assert m2.status_code == 201

    # Filtering by day, city, open status, min_stalls, search query
    assert len(client.get("/api/v1/markets", params={"day": "Saturday"}).json()) == 1
    assert len(client.get("/api/v1/markets", params={"city": "PortDemo"}).json()) == 1
    assert len(client.get("/api/v1/markets", params={"is_open": True}).json()) == 1
    assert len(client.get("/api/v1/markets", params={"min_stalls": 20}).json()) == 1
    assert len(client.get("/api/v1/markets", params={"q": "Plaza"}).json()) == 1
    assert len(client.get("/api/v1/markets", params={"limit": 1, "offset": 1}).json()) == 1

    # Address endpoints
    addr = client.get(f"/api/v1/markets/{m1_id}/address")
    assert addr.status_code == 200
    assert addr.json()["address"] == "100 Demo Plaza"
    assert addr.json()["city"] == "DemoCity"

    updated_addr = client.patch(
        f"/api/v1/markets/{m1_id}/address",
        headers=headers,
        json={"address": "105 Demo Plaza", "postal_code": "10002"},
    )
    assert updated_addr.status_code == 200
    assert updated_addr.json()["address"] == "105 Demo Plaza"

    # Schedule endpoints & time validation
    sched = client.get(f"/api/v1/markets/{m1_id}/schedule")
    assert sched.status_code == 200
    assert sched.json()["opening_time"] == "07:00"
    assert sched.json()["closing_time"] == "14:00"

    bad_time = client.patch(
        f"/api/v1/markets/{m1_id}/schedule",
        headers=headers,
        json={"opening_time": "25:99"},
    )
    assert bad_time.status_code == 422

    updated_sched = client.patch(
        f"/api/v1/markets/{m1_id}/schedule",
        headers=headers,
        json={"opening_time": "08:00", "closing_time": "15:30"},
    )
    assert updated_sched.status_code == 200
    assert updated_sched.json()["opening_time"] == "08:00"
    assert updated_sched.json()["closing_time"] == "15:30"
