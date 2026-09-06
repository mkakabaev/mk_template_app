from datetime import UTC, datetime, timedelta
from time import perf_counter

import jwt


def _login(client, username: str, password: str, expires_in_mins: int | None = None):
    body = {"username": username, "password": password}
    if expires_in_mins is not None:
        body["expiresInMins"] = expires_in_mins
    return client.post("/auth/login", json=body)


def _auth_header(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def test_credentials_hint_then_login_me_posts(client):
    hint = client.get("/auth/credentials-hint")
    assert hint.status_code == 200
    username = hint.json()["username"]
    password = hint.json()["password"]

    login = _login(client, username, password)
    assert login.status_code == 200
    data = login.json()
    assert data["username"] == username
    assert "accessToken" in data
    assert "refreshToken" in data
    assert "id" in data

    me = client.get("/user/me", headers=_auth_header(data["accessToken"]))
    assert me.status_code == 200
    body = me.json()
    assert body["username"] == username
    assert "password" not in body
    assert body["id"] == data["id"]

    posts = client.get(f"/user/{data['id']}/posts", headers=_auth_header(data["accessToken"]))
    assert posts.status_code == 200
    items = posts.json()["posts"]
    assert len(items) >= 1
    first = items[0]
    assert {"id", "title", "body", "userId", "tags", "commentsCount"} <= first.keys()
    assert 24 <= len(first["body"]) <= 3_072
    assert isinstance(first["commentsCount"], int)

    comments = client.get(f"/posts/{first['id']}/comments", headers=_auth_header(data["accessToken"]))
    assert comments.status_code == 200
    assert "comments" in comments.json()
    assert first["commentsCount"] == len(comments.json()["comments"])


def test_register_creates_posts_and_is_not_in_hint_pool(client):
    register = client.post(
        "/auth/register",
        json={"username": "newbie_1", "password": "secret1", "firstName": "New", "lastName": "User"},
    )
    assert register.status_code == 201
    token = register.json()["accessToken"]
    user_id = register.json()["id"]

    posts = client.get(f"/user/{user_id}/posts", headers=_auth_header(token))
    assert posts.status_code == 200
    assert len(posts.json()["posts"]) >= 3

    duplicate = client.post("/auth/register", json={"username": "newbie_1", "password": "secret1"})
    assert duplicate.status_code == 409

    hints = {client.get("/auth/credentials-hint").json()["username"] for _ in range(20)}
    assert "newbie_1" not in hints


def test_cannot_list_another_users_posts(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()

    other = client.post("/auth/register", json={"username": "otheruser", "password": "secret1"}).json()
    forbidden = client.get(f"/user/{other['id']}/posts", headers=_auth_header(login["accessToken"]))
    assert forbidden.status_code == 403


def test_login_invalid_credentials(client):
    response = _login(client, "no_such_user", "wrong_password")
    assert response.status_code == 401
    body = response.json()
    assert body["code"] == "INVALID_CREDENTIALS"
    assert "message" in body


def test_expired_access_token_code(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()
    me = client.get("/user/me", headers=_auth_header(login["accessToken"]))
    user_id = me.json()["id"]

    expired = jwt.encode(
        {
            "sub": str(user_id),
            "exp": datetime.now(UTC) - timedelta(minutes=1),
            "iat": datetime.now(UTC) - timedelta(hours=1),
            "jti": "expired",
            "typ": "access",
        },
        "test-secret-test-secret-test-secret",
        algorithm="HS256",
    )
    response = client.get("/user/me", headers=_auth_header(expired))
    assert response.status_code == 401
    assert response.json()["code"] == "TOKEN_EXPIRED"


def test_refresh_token_rejected_as_bearer(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()
    response = client.get("/user/me", headers=_auth_header(login["refreshToken"]))
    assert response.status_code == 401
    assert response.json()["code"] == "INVALID_TOKEN"


def test_unauthenticated_me(client):
    response = client.get("/user/me")
    assert response.status_code == 401
    assert response.json()["code"] == "NOT_AUTHENTICATED"


def test_delay_query_applies_to_any_route(client):
    started = perf_counter()
    response = client.get("/auth/credentials-hint", params={"delay": 200})
    elapsed_ms = (perf_counter() - started) * 1000

    assert response.status_code == 200
    assert elapsed_ms >= 180
