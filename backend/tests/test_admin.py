from decimal import Decimal

from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models import Market, Product, Stall, User, UserRole


def _headers(email: str, role: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {create_access_token(email, role=role)}"}


def test_admin_apis_require_administrator_role(
    client: TestClient,
    db_session: Session,
) -> None:
    customer = User(
        name="Customer",
        email="adm-cust@weeklybyte.dev",
        hashed_password=hash_password("cust-pass-123"),
        role=UserRole.CUSTOMER.value,
    )
    shopkeeper = User(
        name="Shopkeeper",
        email="adm-shop@weeklybyte.dev",
        hashed_password=hash_password("shop-pass-123"),
        role=UserRole.SHOPKEEPER.value,
    )
    db_session.add_all([customer, shopkeeper])
    db_session.commit()

    assert client.get("/api/v1/admin/overview").status_code == 401
    assert client.get("/api/v1/admin/overview", headers=_headers(customer.email, customer.role)).status_code == 403
    assert client.get("/api/v1/admin/overview", headers=_headers(shopkeeper.email, shopkeeper.role)).status_code == 403


def test_admin_manage_users_approvals_markets_stalls_and_products(
    client: TestClient,
    db_session: Session,
) -> None:
    admin = User(
        name="Admin",
        email="super-admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    applicant = User(
        name="Applicant",
        email="applicant@weeklybyte.dev",
        hashed_password=hash_password("app-pass-123"),
        role=UserRole.CUSTOMER.value,
    )
    db_session.add_all([admin, applicant])
    db_session.commit()

    admin_h = _headers(admin.email, admin.role)

    # Approve customer as shopkeeper
    promoted = client.post(
        f"/api/v1/admin/users/{applicant.id}/approve-shopkeeper",
        headers=admin_h,
    )
    assert promoted.status_code == 200
    assert promoted.json()["role"] == "shopkeeper"

    # Admin cannot deactivate self via admin endpoint
    assert (
        client.patch(
            f"/api/v1/admin/users/{admin.id}/status",
            headers=admin_h,
            json={"is_active": False},
        ).status_code
        == 400
    )

    # Create market via admin API
    market_resp = client.post(
        "/api/v1/admin/markets",
        headers=admin_h,
        json={
            "name": "[DEMO] Admin Managed Market",
            "location": "Sample Plaza",
            "day_of_week": "Sunday",
            "stall_count": 10,
        },
    )
    assert market_resp.status_code == 201
    market_id = market_resp.json()["id"]

    # Seed pending & rejected stalls + product
    s1 = Stall(
        market_id=market_id,
        owner_id=applicant.id,
        name="[DEMO] Pending Stall 1",
        category="[DEMO] Produce",
        number="DEMO-AP1",
    )
    s2 = Stall(
        market_id=market_id,
        owner_id=applicant.id,
        name="[DEMO] Pending Stall 2",
        category="[DEMO] Bakery",
        number="DEMO-AP2",
    )
    db_session.add_all([s1, s2])
    db_session.flush()

    product = Product(
        stall_id=s1.id,
        name="[DEMO] Sample Apples",
        price=Decimal("2.50"),
        unit="kg",
        is_available=True,
    )
    db_session.add(product)
    db_session.commit()

    # Pending stall approvals queue
    pending = client.get("/api/v1/admin/approvals/stalls", headers=admin_h)
    assert pending.status_code == 200
    assert len(pending.json()) == 2

    # Approve s1, reject s2
    approved = client.post(
        f"/api/v1/admin/approvals/stalls/{s1.id}/approve",
        headers=admin_h,
        json={"note": "Verified demo stall"},
    )
    assert approved.status_code == 200
    assert approved.json()["verification_status"] == "verified"
    assert approved.json()["is_active"] is True

    rejected = client.post(
        f"/api/v1/admin/approvals/stalls/{s2.id}/reject",
        headers=admin_h,
        json={"note": "Incomplete demo details"},
    )
    assert rejected.status_code == 200
    assert rejected.json()["verification_status"] == "rejected"
    assert rejected.json()["is_active"] is False

    # Overview reflects updated counts
    overview = client.get("/api/v1/admin/overview", headers=admin_h)
    assert overview.status_code == 200
    ov = overview.json()
    assert ov["total_users"] == 2
    assert ov["shopkeepers"] == 1
    assert ov["administrators"] == 1
    assert ov["verified_stalls"] == 1
    assert ov["rejected_stalls"] == 1
    assert ov["pending_stalls"] == 0
    assert ov["total_products"] == 1

    # Product moderation: toggle availability & delete
    prod_upd = client.patch(
        f"/api/v1/admin/products/{product.id}/availability",
        headers=admin_h,
        json={"is_available": False},
    )
    assert prod_upd.status_code == 200
    assert prod_upd.json()["is_available"] is False

    assert client.delete(f"/api/v1/admin/products/{product.id}", headers=admin_h).status_code == 204
    assert client.delete(f"/api/v1/admin/stalls/{s2.id}", headers=admin_h).status_code == 204
    assert client.delete(f"/api/v1/admin/markets/{market_id}", headers=admin_h).status_code == 204
