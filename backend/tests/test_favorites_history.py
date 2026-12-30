from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models import Market, Stall, User, UserRole


def _headers(email: str, role: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {create_access_token(email, role=role)}"}


def test_favorites_and_recently_viewed_persistence_and_clearing(
    client: TestClient,
    db_session: Session,
) -> None:
    user1 = User(
        name="User One",
        email="fav-u1@weeklybyte.dev",
        hashed_password=hash_password("pass-one-123"),
        role=UserRole.CUSTOMER.value,
    )
    user2 = User(
        name="User Two",
        email="fav-u2@weeklybyte.dev",
        hashed_password=hash_password("pass-two-123"),
        role=UserRole.CUSTOMER.value,
    )
    market = Market(
        name="[DEMO] Sunday Market",
        location="Sample Square",
        day_of_week="Sunday",
        stall_count=2,
    )
    db_session.add_all([user1, user2, market])
    db_session.flush()

    stall1 = Stall(
        market_id=market.id,
        name="[DEMO] Harvest Greens",
        category="[DEMO] Fresh Produce",
        number="DEMO-F01",
    )
    stall2 = Stall(
        market_id=market.id,
        name="[DEMO] Bread & Grain",
        category="[DEMO] Bakery",
        number="DEMO-F02",
    )
    db_session.add_all([stall1, stall2])
    db_session.commit()

    u1 = _headers(user1.email, user1.role)
    u2 = _headers(user2.email, user2.role)

    # Auth required
    assert client.get("/api/v1/favorites/stalls").status_code == 401
    assert client.get("/api/v1/history").status_code == 401

    # Add favorite stall
    add1 = client.post(f"/api/v1/favorites/stalls/{stall1.id}", headers=u1)
    assert add1.status_code == 201
    assert add1.json()["stall"]["name"] == "[DEMO] Harvest Greens"

    # Duplicate favorite rejected (409)
    assert client.post(f"/api/v1/favorites/stalls/{stall1.id}", headers=u1).status_code == 409

    # Status check and user isolation
    assert client.get(f"/api/v1/favorites/stalls/{stall1.id}/status", headers=u1).json()["is_favorite"] is True
    assert client.get(f"/api/v1/favorites/stalls/{stall1.id}/status", headers=u2).json()["is_favorite"] is False

    # Add second favorite & filter by market
    assert client.post(f"/api/v1/favorites/stalls/{stall2.id}", headers=u1).status_code == 201
    assert len(client.get("/api/v1/favorites/stalls", headers=u1, params={"market_id": market.id}).json()) == 2
    assert len(client.get("/api/v1/favorites/stalls", headers=u2).json()) == 0

    # Remove single favorite & clear remaining
    assert client.delete(f"/api/v1/favorites/stalls/{stall1.id}", headers=u1).status_code == 204
    cleared_favs = client.delete("/api/v1/favorites/stalls", headers=u1)
    assert cleared_favs.status_code == 200
    assert cleared_favs.json()["deleted_count"] == 1
    assert client.get("/api/v1/favorites/stalls", headers=u1).json() == []

    # Recently viewed validation: must provide exactly one target
    assert client.post("/api/v1/history", headers=u1, json={}).status_code == 422
    assert (
        client.post(
            "/api/v1/history",
            headers=u1,
            json={"stall_id": stall1.id, "market_id": market.id},
        ).status_code
        == 422
    )

    # Record stall view twice -> upserts view_count=2
    v1 = client.post("/api/v1/history", headers=u1, json={"stall_id": stall1.id})
    assert v1.status_code == 201
    assert v1.json()["view_count"] == 1
    rec1_id = v1.json()["id"]

    v1_again = client.post("/api/v1/history", headers=u1, json={"stall_id": stall1.id})
    assert v1_again.status_code == 201
    assert v1_again.json()["id"] == rec1_id
    assert v1_again.json()["view_count"] == 2

    # Record market view
    vm = client.post("/api/v1/history", headers=u1, json={"market_id": market.id})
    assert vm.status_code == 201
    assert vm.json()["market"]["name"] == "[DEMO] Sunday Market"

    # Filter history by item_type
    assert len(client.get("/api/v1/history", headers=u1).json()) == 2
    assert len(client.get("/api/v1/history", headers=u1, params={"item_type": "stall"}).json()) == 1
    assert len(client.get("/api/v1/history", headers=u1, params={"item_type": "market"}).json()) == 1

    # User2 cannot delete user1's record
    assert client.delete(f"/api/v1/history/{rec1_id}", headers=u2).status_code == 404

    # Clear only stall history, then clear remaining
    clear_stalls = client.delete("/api/v1/history", headers=u1, params={"item_type": "stall"})
    assert clear_stalls.status_code == 200
    assert clear_stalls.json()["deleted_count"] == 1
    assert len(client.get("/api/v1/history", headers=u1).json()) == 1

    clear_all = client.delete("/api/v1/history", headers=u1)
    assert clear_all.status_code == 200
    assert clear_all.json()["deleted_count"] == 1
    assert client.get("/api/v1/history", headers=u1).json() == []
