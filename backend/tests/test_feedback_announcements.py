from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password
from app.models import Market, Stall, User, UserRole


def _headers(email: str, role: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {create_access_token(email, role=role)}"}


def test_feedback_reports_and_admin_moderation(
    client: TestClient,
    db_session: Session,
) -> None:
    admin = User(
        name="Admin",
        email="fb-admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    customer = User(
        name="Customer",
        email="fb-customer@weeklybyte.dev",
        hashed_password=hash_password("cust-pass-123"),
        role=UserRole.CUSTOMER.value,
    )
    market = Market(
        name="[DEMO] Feedback Market",
        location="Sample Location",
        day_of_week="Sunday",
        stall_count=1,
    )
    db_session.add_all([admin, customer, market])
    db_session.flush()

    stall = Stall(
        market_id=market.id,
        name="[DEMO] Sample Stall",
        category="[DEMO] Fresh Produce",
        number="DEMO-FB1",
    )
    db_session.add(stall)
    db_session.commit()

    cust_h = _headers(customer.email, customer.role)
    admin_h = _headers(admin.email, admin.role)

    # Customer feedback
    fb = client.post(
        "/api/v1/feedback",
        headers=cust_h,
        json={"stall_id": stall.id, "rating": 5, "comment": "Clean and friendly demo stall"},
    )
    assert fb.status_code == 201
    assert fb.json()["feedback_type"] == "general_feedback"
    assert fb.json()["rating"] == 5

    # Invalid rating rejected
    assert (
        client.post(
            "/api/v1/feedback",
            headers=cust_h,
            json={"stall_id": stall.id, "rating": 6},
        ).status_code
        == 422
    )

    # Incorrect stall report
    inc = client.post(
        "/api/v1/feedback/incorrect-stall",
        headers=cust_h,
        json={
            "stall_id": stall.id,
            "reported_stall_number": "DEMO-FB2",
            "comment": "Sign shows stall number DEMO-FB2 instead of DEMO-FB1",
        },
    )
    assert inc.status_code == 201
    assert inc.json()["feedback_type"] == "incorrect_stall_report"
    assert inc.json()["rating"] is None
    report_id = inc.json()["id"]

    # Missing shop report
    miss = client.post(
        "/api/v1/feedback/missing-shop",
        headers=cust_h,
        json={
            "market_id": market.id,
            "reported_shop_name": "[DEMO] Corner Spice Shop",
            "reported_stall_number": "DEMO-FB9",
            "comment": "Not yet listed in the market directory",
        },
    )
    assert miss.status_code == 201
    assert miss.json()["feedback_type"] == "missing_shop_report"

    # Customer can see their own submissions, not admin queue
    assert len(client.get("/api/v1/feedback/mine", headers=cust_h).json()) == 3
    assert client.get("/api/v1/feedback", headers=cust_h).status_code == 403

    # Admin filters & resolves report
    open_reports = client.get(
        "/api/v1/feedback",
        headers=admin_h,
        params={"feedback_type": "incorrect_stall_report", "status": "open"},
    )
    assert open_reports.status_code == 200
    assert len(open_reports.json()) == 1

    resolved = client.patch(
        f"/api/v1/feedback/{report_id}/status",
        headers=admin_h,
        json={"status": "resolved", "resolution_note": "Updated stall number"},
    )
    assert resolved.status_code == 200
    assert resolved.json()["status"] == "resolved"


def test_market_announcements_crud_and_filtering(
    client: TestClient,
    db_session: Session,
) -> None:
    admin = User(
        name="Admin",
        email="ann-admin@weeklybyte.dev",
        hashed_password=hash_password("admin-pass-123"),
        role=UserRole.ADMINISTRATOR.value,
    )
    customer = User(
        name="Customer",
        email="ann-customer@weeklybyte.dev",
        hashed_password=hash_password("cust-pass-123"),
        role=UserRole.CUSTOMER.value,
    )
    market = Market(
        name="[DEMO] Announcement Market",
        location="Sample Location",
        day_of_week="Wednesday",
        stall_count=5,
    )
    db_session.add_all([admin, customer, market])
    db_session.commit()

    admin_h = _headers(admin.email, admin.role)
    cust_h = _headers(customer.email, customer.role)

    # Customer cannot create announcements
    assert (
        client.post(
            "/api/v1/announcements",
            headers=cust_h,
            json={"title": "Nope", "body": "Not allowed"},
        ).status_code
        == 403
    )

    # Global announcement
    glob = client.post(
        "/api/v1/announcements",
        headers=admin_h,
        json={
            "title": "[DEMO] Global Notice",
            "body": "Demonstration platform notice",
        },
    )
    assert glob.status_code == 201

    # Market-specific announcement
    mkt = client.post(
        "/api/v1/announcements",
        headers=admin_h,
        json={
            "market_id": market.id,
            "title": "[DEMO] Holiday Hours",
            "body": "Sample schedule update",
        },
    )
    assert mkt.status_code == 201
    mkt_ann_id = mkt.json()["id"]

    # Public listing with include_global toggle
    assert (
        len(
            client.get(
                "/api/v1/announcements",
                params={"market_id": market.id, "include_global": True},
            ).json()
        )
        == 2
    )
    assert (
        len(
            client.get(
                "/api/v1/announcements",
                params={"market_id": market.id, "include_global": False},
            ).json()
        )
        == 1
    )

    # Update & deactivate announcement
    upd = client.patch(
        f"/api/v1/announcements/{mkt_ann_id}",
        headers=admin_h,
        json={"is_active": False},
    )
    assert upd.status_code == 200
    assert upd.json()["is_active"] is False

    # Active-only hides deactivated item
    assert len(client.get("/api/v1/announcements", params={"active_only": True}).json()) == 1
    assert len(client.get("/api/v1/announcements", params={"active_only": False}).json()) == 2

    # Delete
    assert client.delete(f"/api/v1/announcements/{mkt_ann_id}", headers=admin_h).status_code == 204
    assert client.get(f"/api/v1/announcements/{mkt_ann_id}").status_code == 404
