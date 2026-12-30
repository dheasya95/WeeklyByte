from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models import Category, Market, User, UserRole


def _headers(email: str, role: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {create_access_token(email, role=role)}"}


def test_stall_registration_search_update_and_verification(
    client: TestClient,
    db_session: Session,
) -> None:
    admin = User(
        name="Admin",
        email="stall-admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    owner = User(
        name="Owner",
        email="owner@weeklybyte.dev",
        hashed_password=hash_password("owner-pass-123"),
        role=UserRole.SHOPKEEPER.value,
    )
    other_shopkeeper = User(
        name="Other Shopkeeper",
        email="other@weeklybyte.dev",
        hashed_password=hash_password("other-pass-123"),
        role=UserRole.SHOPKEEPER.value,
    )
    market = Market(
        name="[DEMO] Stall Test Market",
        location="Sample Location",
        day_of_week="Sunday",
        stall_count=10,
    )
    category = Category(
        name="[DEMO] Fresh Produce",
        slug="demo-fresh-produce",
        description="Sample category",
    )
    db_session.add_all([admin, owner, other_shopkeeper, market, category])
    db_session.commit()

    admin_h = _headers(admin.email, admin.role)
    owner_h = _headers(owner.email, owner.role)
    other_h = _headers(other_shopkeeper.email, other_shopkeeper.role)

    # Categories endpoint
    cats = client.get("/api/v1/stalls/categories")
    assert cats.status_code == 200
    assert len(cats.json()) == 1

    # Register stall defaults to pending verification
    created = client.post(
        "/api/v1/stalls",
        headers=owner_h,
        json={
            "market_id": market.id,
            "category_id": category.id,
            "name": "[DEMO] Sunny Greens Shop",
            "category": "[DEMO] Fresh Produce",
            "number": "DEMO-S01",
            "description": "Demonstration produce stall",
        },
    )
    assert created.status_code == 201
    stall = created.json()
    stall_id = stall["id"]
    assert stall["owner_id"] == owner.id
    assert stall["verification_status"] == "pending"

    # Duplicate stall number in same market is rejected (409)
    dup = client.post(
        "/api/v1/stalls",
        headers=owner_h,
        json={
            "market_id": market.id,
            "name": "[DEMO] Duplicate Number",
            "category": "[DEMO] Fresh Produce",
            "number": "DEMO-S01",
        },
    )
    assert dup.status_code == 409

    # Owner can update stall, cannot self-verify
    updated = client.patch(
        f"/api/v1/stalls/{stall_id}",
        headers=owner_h,
        json={
            "name": "[DEMO] Sunny Greens Updated",
            "number": "DEMO-S02",
            "verification_status": "verified",  # ignored!
        },
    )
    assert updated.status_code == 200
    assert updated.json()["name"] == "[DEMO] Sunny Greens Updated"
    assert updated.json()["number"] == "DEMO-S02"
    assert updated.json()["verification_status"] == "pending"

    # Another shopkeeper cannot update someone else's stall (403)
    forbidden_update = client.patch(
        f"/api/v1/stalls/{stall_id}",
        headers=other_h,
        json={"name": "Hijack"},
    )
    assert forbidden_update.status_code == 403

    # Only administrator can update verification status
    assert (
        client.patch(
            f"/api/v1/stalls/{stall_id}/verification",
            headers=owner_h,
            json={"verification_status": "verified"},
        ).status_code
        == 403
    )

    verified = client.patch(
        f"/api/v1/stalls/{stall_id}/verification",
        headers=admin_h,
        json={
            "verification_status": "verified",
            "verification_note": "Checked demo stall record",
        },
    )
    assert verified.status_code == 200
    assert verified.json()["verification_status"] == "verified"
    assert verified.json()["verification_note"] == "Checked demo stall record"

    # Search & filter
    assert len(client.get("/api/v1/stalls", params={"q": "Updated"}).json()) == 1
    assert len(client.get("/api/v1/stalls", params={"number": "DEMO-S02"}).json()) == 1
    assert len(client.get("/api/v1/stalls", params={"category": "Produce"}).json()) == 1
    assert (
        len(
            client.get(
                "/api/v1/stalls",
                params={"verification_status": "verified"},
            ).json()
        )
        == 1
    )
    assert (
        len(
            client.get(
                "/api/v1/stalls",
                params={"verification_status": "pending"},
            ).json()
        )
        == 0
    )
