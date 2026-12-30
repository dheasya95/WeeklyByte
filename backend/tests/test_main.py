from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_check() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "ok"
    assert data["service"] == "WeeklyByte API"


def test_calculate_rainwater() -> None:
    response = client.post(
        "/api/v1/calculate",
        json={"roof_area_sqm": 100.0, "rainfall_mm": 800.0, "runoff_coefficient": 0.85},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["harvestable_liters"] == 68000.0
