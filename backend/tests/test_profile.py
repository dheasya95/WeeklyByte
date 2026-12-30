from fastapi.testclient import TestClient


def _register(client: TestClient, name: str, email: str, password: str) -> dict[str, str]:
    resp = client.post(
        "/api/v1/auth/register",
        json={"name": name, "email": email, "password": password},
    )
    assert resp.status_code == 201
    token = resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def test_profile_requires_authentication(client: TestClient) -> None:
    assert client.get("/api/v1/profile").status_code == 401
    assert client.patch("/api/v1/profile", json={"name": "Nope"}).status_code == 401
    assert client.get("/api/v1/profile/account").status_code == 401
    assert (
        client.put("/api/v1/profile/phone", json={"phone_number": "+1 555 010 2020"}).status_code
        == 401
    )
    assert client.delete("/api/v1/profile/account").status_code == 401


def test_profile_update_ignores_privileged_fields(client: TestClient) -> None:
    headers = _register(client, "Taylor", "taylor@weeklybyte.dev", "taylor-pass-123")

    get_resp = client.get("/api/v1/profile", headers=headers)
    assert get_resp.status_code == 200
    assert "hashed_password" not in get_resp.json()

    update_resp = client.patch(
        "/api/v1/profile",
        headers=headers,
        json={
            "name": "Taylor Swiftly",
            "bio": "Weekend market explorer",
            "avatar_url": "https://example.com/avatar.png",
            # Attempted privilege escalation should be ignored:
            "role": "administrator",
            "is_active": False,
        },
    )
    assert update_resp.status_code == 200
    data = update_resp.json()
    assert data["name"] == "Taylor Swiftly"
    assert data["bio"] == "Weekend market explorer"
    assert data["avatar_url"] == "https://example.com/avatar.png"
    assert data["role"] == "customer"
    assert data["is_active"] is True

    account_resp = client.get("/api/v1/profile/account", headers=headers)
    assert account_resp.status_code == 200
    assert account_resp.json()["email"] == "taylor@weeklybyte.dev"
    assert "hashed_password" not in account_resp.json()


def test_phone_validation_uniqueness_and_removal(client: TestClient) -> None:
    user1 = _register(client, "User One", "u1@weeklybyte.dev", "password-one-123")
    user2 = _register(client, "User Two", "u2@weeklybyte.dev", "password-two-123")

    # Invalid phone format
    bad = client.put("/api/v1/profile/phone", headers=user1, json={"phone_number": "abc"})
    assert bad.status_code == 422

    # Valid phone
    ok = client.put(
        "/api/v1/profile/phone",
        headers=user1,
        json={"phone_number": "+1 555-010-2020"},
    )
    assert ok.status_code == 200
    assert ok.json()["phone_number"] == "+1 555-010-2020"

    # Duplicate phone rejected for another user
    dup = client.put(
        "/api/v1/profile/phone",
        headers=user2,
        json={"phone_number": "+1 555-010-2020"},
    )
    assert dup.status_code == 409

    # Remove phone
    removed = client.delete("/api/v1/profile/phone", headers=user1)
    assert removed.status_code == 200
    assert removed.json()["phone_number"] is None


def test_password_change_and_account_deactivation(client: TestClient) -> None:
    headers = _register(client, "Jordan", "jordan@weeklybyte.dev", "old-pass-123")

    wrong = client.post(
        "/api/v1/profile/password",
        headers=headers,
        json={"current_password": "wrong-password", "new_password": "new-secure-pass-456"},
    )
    assert wrong.status_code == 400

    changed = client.post(
        "/api/v1/profile/password",
        headers=headers,
        json={"current_password": "old-pass-123", "new_password": "new-secure-pass-456"},
    )
    assert changed.status_code == 200

    login_new = client.post(
        "/api/v1/auth/login",
        json={"email": "jordan@weeklybyte.dev", "password": "new-secure-pass-456"},
    )
    assert login_new.status_code == 200

    deactivate = client.delete("/api/v1/profile/account", headers=headers)
    assert deactivate.status_code == 200

    # Token is immediately rejected because is_active is now False.
    assert client.get("/api/v1/profile", headers=headers).status_code == 401
