from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models import Category, Market, Stall, User, UserRole


def _headers(email: str, role: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {create_access_token(email, role=role)}"}


def test_products_crud_search_price_availability_and_rbac(
    client: TestClient,
    db_session: Session,
) -> None:
    admin = User(
        name="Admin",
        email="prod-admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    owner = User(
        name="Owner",
        email="prod-owner@weeklybyte.dev",
        hashed_password=hash_password("owner-pass-123"),
        role=UserRole.SHOPKEEPER.value,
    )
    other = User(
        name="Other",
        email="prod-other@weeklybyte.dev",
        hashed_password=hash_password("other-pass-123"),
        role=UserRole.SHOPKEEPER.value,
    )
    customer = User(
        name="Customer",
        email="prod-cust@weeklybyte.dev",
        hashed_password=hash_password("cust-pass-123"),
        role=UserRole.CUSTOMER.value,
    )
    market = Market(
        name="[DEMO] Produce Market",
        location="Sample Location",
        day_of_week="Sunday",
        stall_count=1,
    )
    category = Category(
        name="[DEMO] Fresh Produce",
        slug="demo-produce-products",
        description="Sample category",
    )
    db_session.add_all([admin, owner, other, customer, market, category])
    db_session.flush()

    stall = Stall(
        market_id=market.id,
        category_id=category.id,
        owner_id=owner.id,
        name="[DEMO] Harvest Greens Shop",
        category="[DEMO] Fresh Produce",
        number="DEMO-P01",
    )
    db_session.add(stall)
    db_session.commit()

    owner_h = _headers(owner.email, owner.role)
    other_h = _headers(other.email, other.role)
    cust_h = _headers(customer.email, customer.role)
    admin_h = _headers(admin.email, admin.role)

    payload = {
        "stall_id": stall.id,
        "category_id": category.id,
        "name": "[DEMO] Organic Spinach Bunch",
        "description": "Sample demonstration item",
        "price": "3.50",
        "unit": "bunch",
    }

    # Customers and non-owner shopkeepers cannot add products
    assert client.post("/api/v1/products", headers=cust_h, json=payload).status_code == 403
    assert client.post("/api/v1/products", headers=other_h, json=payload).status_code == 403

    # Owner adds product
    created = client.post("/api/v1/products", headers=owner_h, json=payload)
    assert created.status_code == 201
    product_id = created.json()["id"]
    assert created.json()["price"] == "3.50"
    assert created.json()["is_available"] is True

    # Invalid price rejected (422)
    bad_price = client.patch(
        f"/api/v1/products/{product_id}/price",
        headers=owner_h,
        json={"price": "0.00"},
    )
    assert bad_price.status_code == 422

    # Update price & unit
    price_upd = client.patch(
        f"/api/v1/products/{product_id}/price",
        headers=owner_h,
        json={"price": "4.25", "unit": "500g bag"},
    )
    assert price_upd.status_code == 200
    assert price_upd.json()["price"] == "4.25"
    assert price_upd.json()["unit"] == "500g bag"

    # Toggle availability
    avail = client.patch(
        f"/api/v1/products/{product_id}/availability",
        headers=owner_h,
        json={"is_available": False},
    )
    assert avail.status_code == 200
    assert avail.json()["is_available"] is False

    # Search & filters
    assert len(client.get("/api/v1/products", params={"q": "Spinach"}).json()) == 1
    assert len(client.get("/api/v1/products", params={"market_id": market.id}).json()) == 1
    assert len(client.get("/api/v1/products", params={"min_price": "4.00", "max_price": "5.00"}).json()) == 1
    assert len(client.get("/api/v1/products", params={"is_available": False}).json()) == 1
    assert len(client.get("/api/v1/products", params={"is_available": True}).json()) == 0

    # Other shopkeeper cannot update or delete
    assert (
        client.patch(
            f"/api/v1/products/{product_id}",
            headers=other_h,
            json={"name": "Unauthorized"},
        ).status_code
        == 403
    )

    # Admin can update and delete
    adm_upd = client.patch(
        f"/api/v1/products/{product_id}",
        headers=admin_h,
        json={"name": "[DEMO] Spinach Bag Updated"},
    )
    assert adm_upd.status_code == 200
    assert adm_upd.json()["name"] == "[DEMO] Spinach Bag Updated"

    deleted = client.delete(f"/api/v1/products/{product_id}", headers=admin_h)
    assert deleted.status_code == 204
    assert client.get(f"/api/v1/products/{product_id}").status_code == 404
