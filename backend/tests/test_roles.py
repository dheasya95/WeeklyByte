from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, decode_access_token, hash_password
from app.models.user import User, UserRole


def test_password_is_hashed_and_jwt_contains_role(
    client: TestClient,
    db_session: Session,
) -> None:
    resp = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Sam",
            "email": "sam@weeklybyte.dev",
            "password": "my-secret-password",
            "role": "shopkeeper",
        },
    )
    assert resp.status_code == 201
    token = resp.json()["access_token"]
    payload = decode_access_token(token)
    assert payload["sub"] == "sam@weeklybyte.dev"
    assert payload["role"] == "shopkeeper"

    stored = db_session.query(User).filter(User.email == "sam@weeklybyte.dev").one()
    assert stored.hashed_password != "my-secret-password"
    assert stored.hashed_password.startswith("pbkdf2_sha256$")


def test_self_registration_blocks_administrator_role(client: TestClient) -> None:
    resp = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Attempt",
            "email": "nope@weeklybyte.dev",
            "password": "strong-password-123",
            "role": "administrator",
        },
    )
    assert resp.status_code == 403


def test_rbac_customer_shopkeeper_and_administrator(
    client: TestClient,
    db_session: Session,
) -> None:
    # Provision an administrator directly in DB.
    admin = User(
        name="Admin User",
        email="admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    db_session.add(admin)
    db_session.commit()
    admin_headers = {
        "Authorization": f"Bearer {create_access_token(admin.email, role=admin.role)}"
    }

    # Register customer & shopkeeper.
    customer_resp = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Customer User",
            "email": "customer@weeklybyte.dev",
            "password": "customer-pass-123",
        },
    )
    assert customer_resp.status_code == 201
    customer_id = customer_resp.json()["user"]["id"]
    customer_headers = {
        "Authorization": f"Bearer {customer_resp.json()['access_token']}"
    }

    shopkeeper_resp = client.post(
        "/api/v1/auth/register",
        json={
            "name": "Shopkeeper User",
            "email": "shopkeeper@weeklybyte.dev",
            "password": "shopkeeper-pass-123",
            "role": "shopkeeper",
        },
    )
    assert shopkeeper_resp.status_code == 201
    shopkeeper_headers = {
        "Authorization": f"Bearer {shopkeeper_resp.json()['access_token']}"
    }

    market_payload = {
        "name": "[DEMO] Role Test Market",
        "location": "Sample Location",
        "day_of_week": "Sunday",
        "stall_count": 1,
    }

    # Only administrator can create markets.
    assert client.post("/api/v1/markets", headers=customer_headers, json=market_payload).status_code == 403
    assert client.post("/api/v1/markets", headers=shopkeeper_headers, json=market_payload).status_code == 403
    created_market = client.post("/api/v1/markets", headers=admin_headers, json=market_payload)
    assert created_market.status_code == 201
    market_id = created_market.json()["id"]

    stall_payload = {
        "market_id": market_id,
        "name": "[DEMO] Shopkeeper Stall",
        "category": "[DEMO] Fresh Produce",
        "number": "DEMO-R01",
    }

    # Customer cannot create stalls; shopkeeper can.
    assert client.post("/api/v1/stalls", headers=customer_headers, json=stall_payload).status_code == 403
    assert client.post("/api/v1/stalls", headers=shopkeeper_headers, json=stall_payload).status_code == 201

    # Administrator can list users and promote customer to shopkeeper.
    assert client.get("/api/v1/auth/users", headers=customer_headers).status_code == 403
    users_resp = client.get("/api/v1/auth/users", headers=admin_headers)
    assert users_resp.status_code == 200
    assert len(users_resp.json()) == 3

    promote_resp = client.patch(
        f"/api/v1/auth/users/{customer_id}/role",
        headers=admin_headers,
        json={"role": "shopkeeper"},
    )
    assert promote_resp.status_code == 200
    assert promote_resp.json()["role"] == "shopkeeper"
