from datetime import UTC, datetime, timedelta
from time import perf_counter

import pytest
from starlette.websockets import WebSocketDisconnect
import jwt


def _login(client, username: str, password: str, expires_in_seconds: int | None = None):
    body: dict[str, str | int] = {"username": username, "password": password}
    if expires_in_seconds is not None:
        body["expiresInSeconds"] = expires_in_seconds
    return client.post("/auth/login", json=body)


_TEST_SECRET = "test-secret-test-secret-test-secret"


def _auth_header(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def _like_item(message: dict, target_id: str) -> dict:
    return next(item for item in message["items"] if item["targetId"] == target_id)


def _token_ttl_seconds(token: str) -> int:
    payload = jwt.decode(token, _TEST_SECRET, algorithms=["HS256"], options={"verify_exp": False})
    return int(payload["exp"]) - int(payload["iat"])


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
    assert {"id", "title", "body", "userId", "tags", "commentsCount", "likesCount", "likedByMe"} <= first.keys()
    assert first["likesCount"] == 0
    assert first["likedByMe"] is False
    assert 24 <= len(first["body"]) <= 3_072
    assert isinstance(first["commentsCount"], int)
    assert "createdAt" in first

    comments = client.get(f"/posts/{first['id']}/comments", headers=_auth_header(data["accessToken"]))
    assert comments.status_code == 200
    assert "comments" in comments.json()
    assert first["commentsCount"] == len(comments.json()["comments"])


def test_list_users_requires_auth_and_returns_seeded_directory(client):
    anonymous = client.get("/users")
    assert anonymous.status_code == 401

    hint = client.get("/auth/credentials-hint")
    login = _login(client, hint.json()["username"], hint.json()["password"])
    assert login.status_code == 200

    response = client.get("/users", headers=_auth_header(login.json()["accessToken"]))
    assert response.status_code == 200
    users = response.json()["users"]
    assert len(users) == 3
    assert [user["username"] for user in users] == sorted(user["username"] for user in users)
    first = users[0]
    assert {"id", "username", "firstName", "lastName"} <= first.keys()
    assert "password" not in first
    assert login.json()["id"] in {user["id"] for user in users}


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


def test_can_list_another_users_posts(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()

    other = client.post("/auth/register", json={"username": "otheruser", "password": "secret1"}).json()
    response = client.get(f"/user/{other['id']}/posts", headers=_auth_header(login["accessToken"]))
    assert response.status_code == 200
    posts = response.json()["posts"]
    assert len(posts) >= 1
    assert {post["userId"] for post in posts} == {other["id"]}


def test_can_list_comments_on_another_users_post(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()

    other = client.post("/auth/register", json={"username": "commented", "password": "secret1"}).json()
    posts = client.get(f"/user/{other['id']}/posts", headers=_auth_header(login["accessToken"])).json()["posts"]
    post = next(item for item in posts if item["commentsCount"] > 0)

    response = client.get(f"/posts/{post['id']}/comments", headers=_auth_header(login["accessToken"]))
    assert response.status_code == 200
    comments = response.json()["comments"]
    assert len(comments) == post["commentsCount"]
    assert {comment["postId"] for comment in comments} == {post["id"]}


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
        _TEST_SECRET,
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


def test_login_expires_in_seconds(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"], expires_in_seconds=15).json()
    assert _token_ttl_seconds(login["accessToken"]) == 15


def test_login_expires_in_seconds_rejected_below_one(client):
    hint = client.get("/auth/credentials-hint").json()
    response = _login(client, hint["username"], hint["password"], expires_in_seconds=0)
    assert response.status_code == 400
    assert response.json()["code"] == "INVALID_EXPIRES_IN"


def test_refresh_issues_new_pair(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()

    response = client.post("/auth/refresh", json={"refreshToken": login["refreshToken"], "expiresInSeconds": 20})
    assert response.status_code == 200
    data = response.json()
    assert data["id"] == login["id"]
    assert data["username"] == login["username"]
    assert data["accessToken"] != login["accessToken"]
    assert data["refreshToken"] != login["refreshToken"]
    assert _token_ttl_seconds(data["accessToken"]) == 20

    me = client.get("/user/me", headers=_auth_header(data["accessToken"]))
    assert me.status_code == 200
    assert me.json()["id"] == login["id"]


def test_refresh_rejects_access_token(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()
    response = client.post("/auth/refresh", json={"refreshToken": login["accessToken"]})
    assert response.status_code == 401
    assert response.json()["code"] == "INVALID_TOKEN"


def test_refresh_expired_refresh_token(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()
    user_id = login["id"]

    expired = jwt.encode(
        {
            "sub": str(user_id),
            "exp": datetime.now(UTC) - timedelta(seconds=1),
            "iat": datetime.now(UTC) - timedelta(hours=1),
            "jti": "expired-refresh",
            "typ": "refresh",
        },
        _TEST_SECRET,
        algorithm="HS256",
    )
    response = client.post("/auth/refresh", json={"refreshToken": expired})
    assert response.status_code == 401
    assert response.json()["code"] == "TOKEN_EXPIRED"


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


def test_access_log_appends_ttl_when_bearer_present():
    import logging
    from time import time

    from mk_backend.access_log import AccessFormatter, set_access_token_exp

    set_access_token_exp(int(time()) + 15)
    formatter = AccessFormatter(fmt='%(client_addr)s - "%(request_line)s" %(status_code)s', use_colors=False)
    record = logging.LogRecord("uvicorn.access", logging.INFO, "", 0, "", (), None)
    record.args = ("127.0.0.1:1", "GET", "/user/me", "1.1", 200)
    formatted = formatter.formatMessage(record)
    set_access_token_exp(None)

    assert "200 OK" in formatted
    assert "ttl=" in formatted
    remaining = int(formatted.rsplit("ttl=", 1)[1].removesuffix("s"))
    assert 10 <= remaining <= 15


def test_access_log_expired_ttl_says_expired():
    import logging
    from time import time

    from mk_backend.access_log import AccessFormatter, set_access_token_exp

    set_access_token_exp(int(time()) - 14)
    formatter = AccessFormatter(fmt='%(client_addr)s - "%(request_line)s" %(status_code)s', use_colors=False)
    record = logging.LogRecord("uvicorn.access", logging.INFO, "", 0, "", (), None)
    record.args = ("127.0.0.1:1", "GET", "/user/me", "1.1", 401)
    formatted = formatter.formatMessage(record)
    set_access_token_exp(None)

    assert "ttl=expired 1" in formatted
    assert "s ago" in formatted


def test_bearer_exp_from_authorization_header():
    from time import time

    from mk_backend.middleware import _bearer_exp_from_scope
    from mk_backend.security import TOKEN_TYPE_ACCESS, create_token

    token = create_token("user-1", TOKEN_TYPE_ACCESS, "secret", timedelta(seconds=30))
    exp = _bearer_exp_from_scope({"headers": [(b"authorization", f"Bearer {token}".encode())]})
    assert exp is not None
    assert abs(exp - (time() + 30)) < 2
    assert _bearer_exp_from_scope({"headers": []}) is None
    assert _bearer_exp_from_scope({"headers": [(b"authorization", b"Basic x")]}) is None


def _other_user(client, username: str) -> dict:
    return client.post("/auth/register", json={"username": username, "password": "secret1"}).json()


def _first_post(client, token: str, user_id: str) -> dict:
    posts = client.get(f"/user/{user_id}/posts", headers=_auth_header(token)).json()["posts"]
    assert posts
    return posts[0]


def test_toggle_post_like_and_hide_own_content(client):
    hint = client.get("/auth/credentials-hint").json()
    owner = _login(client, hint["username"], hint["password"]).json()
    liker = _other_user(client, "liker_post")
    post = _first_post(client, liker["accessToken"], owner["id"])
    assert post["likesCount"] == 0
    assert post["likedByMe"] is False

    own = client.post(f"/posts/{post['id']}/like", headers=_auth_header(owner["accessToken"]))
    assert own.status_code == 403
    assert own.json()["code"] == "OWN_CONTENT"

    missing = client.post("/posts/missing-post/like", headers=_auth_header(liker["accessToken"]))
    assert missing.status_code == 404
    assert missing.json()["code"] == "NOT_FOUND"

    liked = client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
    assert liked.status_code == 200
    assert liked.json() == {"likesCount": 1, "likedByMe": True}

    listed = client.get(f"/user/{owner['id']}/posts", headers=_auth_header(owner["accessToken"])).json()["posts"]
    seen = next(item for item in listed if item["id"] == post["id"])
    assert seen["likesCount"] == 1
    assert seen["likedByMe"] is False

    cleared = client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
    assert cleared.status_code == 200
    assert cleared.json() == {"likesCount": 0, "likedByMe": False}


def test_toggle_comment_like_and_hide_own_content(client):
    hint = client.get("/auth/credentials-hint").json()
    owner = _login(client, hint["username"], hint["password"]).json()
    liker = _other_user(client, "liker_comment")

    users = client.get("/users", headers=_auth_header(liker["accessToken"])).json()["users"]
    comment = None
    for user in users:
        posts = client.get(f"/user/{user['id']}/posts", headers=_auth_header(liker["accessToken"])).json()["posts"]
        for post in posts:
            comments = client.get(f"/posts/{post['id']}/comments", headers=_auth_header(liker["accessToken"])).json()["comments"]
            authored = next((item for item in comments if item["userId"] == owner["id"]), None)
            if authored is not None:
                comment = authored
                break
        if comment is not None:
            break
    assert comment is not None
    assert comment["likesCount"] == 0
    assert comment["likedByMe"] is False

    own = client.post(f"/comments/{comment['id']}/like", headers=_auth_header(owner["accessToken"]))
    assert own.status_code == 403
    assert own.json()["code"] == "OWN_CONTENT"

    missing = client.post("/comments/missing-comment/like", headers=_auth_header(liker["accessToken"]))
    assert missing.status_code == 404

    liked = client.post(f"/comments/{comment['id']}/like", headers=_auth_header(liker["accessToken"]))
    assert liked.status_code == 200
    assert liked.json() == {"likesCount": 1, "likedByMe": True}

    comments = client.get(
        f"/posts/{comment['postId']}/comments",
        headers=_auth_header(owner["accessToken"]),
    ).json()["comments"]
    seen = next(item for item in comments if item["id"] == comment["id"])
    assert seen["likesCount"] == 1
    assert seen["likedByMe"] is False

    cleared = client.post(f"/comments/{comment['id']}/like", headers=_auth_header(liker["accessToken"]))
    assert cleared.json() == {"likesCount": 0, "likedByMe": False}


def test_like_socket_filters_and_debounces(client):
    hint = client.get("/auth/credentials-hint").json()
    owner = _login(client, hint["username"], hint["password"]).json()
    liker = _other_user(client, "liker_socket")
    stranger = _other_user(client, "stranger_socket")
    post = _first_post(client, liker["accessToken"], owner["id"])
    other_post = _first_post(client, liker["accessToken"], stranger["id"])
    headers = {"Authorization": f"Bearer {liker['accessToken']}"}

    with client.websocket_connect("/ws", headers=headers) as socket:
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        socket.send_json({"type": "likes.subscribe", "scope": "userPosts", "userId": owner["id"]})
        caught_up = socket.receive_json()
        assert caught_up["type"] == "likes.updated"
        assert _like_item(caught_up, post["id"]) == {
            "targetType": "post",
            "targetId": post["id"],
            "likesCount": 1,
            "likedByMe": True,
        }

        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        unsubscribed = socket.receive_json()
        assert unsubscribed["type"] == "likes.updated"
        assert unsubscribed["items"] == [
            {"targetType": "post", "targetId": post["id"], "likesCount": 0, "likedByMe": False}
        ]

        socket.send_json({"type": "likes.subscribe", "scope": "userPosts", "userId": stranger["id"]})
        socket.send_json({"type": "likes.unsubscribe", "scope": "userPosts", "userId": owner["id"]})
        stranger_snapshot = socket.receive_json()
        assert _like_item(stranger_snapshot, other_post["id"])["likesCount"] == 0
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        client.post(f"/posts/{other_post['id']}/like", headers=_auth_header(liker["accessToken"]))
        other_only = socket.receive_json()
        assert other_only["items"] == [
            {"targetType": "post", "targetId": other_post["id"], "likesCount": 1, "likedByMe": True}
        ]

        socket.send_json({"type": "likes.unsubscribe", "scope": "userPosts", "userId": stranger["id"]})
        socket.send_json({"type": "likes.subscribe", "scope": "userPosts", "userId": owner["id"]})
        socket.receive_json()
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        burst = socket.receive_json()
        assert burst["items"] == [
            {"targetType": "post", "targetId": post["id"], "likesCount": 1, "likedByMe": True}
        ]


def test_comment_like_socket_is_scoped_to_post(client):
    hint = client.get("/auth/credentials-hint").json()
    owner = _login(client, hint["username"], hint["password"]).json()
    liker = _other_user(client, "liker_comment_socket")
    users = client.get("/users", headers=_auth_header(liker["accessToken"])).json()["users"]
    comment = None
    for user in users:
        posts = client.get(f"/user/{user['id']}/posts", headers=_auth_header(liker["accessToken"])).json()["posts"]
        for post in posts:
            comments = client.get(f"/posts/{post['id']}/comments", headers=_auth_header(liker["accessToken"])).json()["comments"]
            authored = next((item for item in comments if item["userId"] != liker["id"]), None)
            if authored is not None:
                comment = authored
                break
        if comment is not None:
            break
    assert comment is not None
    headers = {"Authorization": f"Bearer {liker['accessToken']}"}

    with client.websocket_connect("/ws", headers=headers) as socket:
        socket.send_json({"type": "likes.subscribe", "scope": "postComments", "postId": "someone-else"})
        client.post(f"/comments/{comment['id']}/like", headers=_auth_header(liker["accessToken"]))
        socket.send_json({"type": "likes.unsubscribe", "scope": "postComments", "postId": "someone-else"})
        socket.send_json({"type": "likes.subscribe", "scope": "postComments", "postId": comment["postId"]})
        snapshot = socket.receive_json()
        assert _like_item(snapshot, comment["id"]) == {
            "targetType": "comment",
            "targetId": comment["id"],
            "likesCount": 1,
            "likedByMe": True,
        }
        client.post(f"/comments/{comment['id']}/like", headers=_auth_header(liker["accessToken"]))
        message = socket.receive_json()
        assert message["items"] == [
            {"targetType": "comment", "targetId": comment["id"], "likesCount": 0, "likedByMe": False}
        ]


def test_like_socket_subscribe_accepts_many_ids(client):
    hint = client.get("/auth/credentials-hint").json()
    owner = _login(client, hint["username"], hint["password"]).json()
    liker = _other_user(client, "liker_many_ids")
    stranger = _other_user(client, "stranger_many_ids")
    post = _first_post(client, liker["accessToken"], owner["id"])
    other_post = _first_post(client, liker["accessToken"], stranger["id"])
    headers = {"Authorization": f"Bearer {liker['accessToken']}"}

    with client.websocket_connect("/ws", headers=headers) as socket:
        socket.send_json(
            {"type": "likes.subscribe", "scope": "userPosts", "userIds": [owner["id"], stranger["id"]]}
        )
        snapshot = socket.receive_json()
        assert {post["id"], other_post["id"]} <= {item["targetId"] for item in snapshot["items"]}
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        client.post(f"/posts/{other_post['id']}/like", headers=_auth_header(liker["accessToken"]))
        message = socket.receive_json()
        assert message["type"] == "likes.updated"
        assert {item["targetId"] for item in message["items"]} == {post["id"], other_post["id"]}

        socket.send_json({"type": "likes.unsubscribe", "scope": "userPosts", "userIds": [owner["id"], stranger["id"]]})
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        socket.send_json({"type": "likes.subscribe", "scope": "userPosts", "userIds": [owner["id"]]})
        socket.receive_json()
        client.post(f"/posts/{post['id']}/like", headers=_auth_header(liker["accessToken"]))
        followed = socket.receive_json()
        assert followed["items"] == [
            {"targetType": "post", "targetId": post["id"], "likesCount": 1, "likedByMe": True}
        ]


def test_like_socket_rejects_missing_token(client):
    with pytest.raises(WebSocketDisconnect) as exc:
        with client.websocket_connect("/ws") as socket:
            socket.receive_json()
    assert exc.value.code == 1008


def test_like_socket_rejects_expired_token(client):
    hint = client.get("/auth/credentials-hint").json()
    login = _login(client, hint["username"], hint["password"]).json()
    expired = jwt.encode(
        {
            "sub": login["id"],
            "exp": datetime.now(UTC) - timedelta(minutes=1),
            "iat": datetime.now(UTC) - timedelta(hours=1),
            "jti": "expired-socket",
            "typ": "access",
        },
        _TEST_SECRET,
        algorithm="HS256",
    )
    with pytest.raises(WebSocketDisconnect) as exc:
        with client.websocket_connect("/ws", headers=_auth_header(expired)) as socket:
            socket.receive_json()
    assert exc.value.code == 1008


def test_access_log_omits_ttl_without_bearer():
    import logging

    from mk_backend.access_log import AccessFormatter, set_access_token_exp

    set_access_token_exp(None)
    formatter = AccessFormatter(fmt='%(client_addr)s - "%(request_line)s" %(status_code)s', use_colors=False)
    record = logging.LogRecord("uvicorn.access", logging.INFO, "", 0, "", (), None)
    record.args = ("127.0.0.1:1", "GET", "/auth/credentials-hint", "1.1", 200)
    formatted = formatter.formatMessage(record)
    assert "ttl=" not in formatted
