import asyncio
import logging
from datetime import UTC, datetime

from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from sqlalchemy.orm import Session, sessionmaker

from mk_backend.access_log import sanitize_device_tag
from mk_backend.config import Settings
from mk_backend.deps import user_from_access_token
from mk_backend.like_notify import (
    AUTH_CLOSE_CODE,
    SCOPE_POST_COMMENTS,
    SCOPE_USER_POSTS,
    LikeNotifier,
    SocketRegistration,
    websocket_client_addr,
)
from mk_backend.security import ApiError, peek_token_exp

router = APIRouter(tags=["realtime"])
logger = logging.getLogger("mk_backend.realtime")

_AUTH_TIMEOUT_SECONDS = 5.0


@router.websocket("/ws")
async def likes_socket(websocket: WebSocket) -> None:
    addr = websocket_client_addr(websocket)
    logger.info("%s - ws connecting", addr)
    await websocket.accept()

    notifier: LikeNotifier = websocket.app.state.like_notifier
    factory: sessionmaker[Session] = websocket.app.state.session_factory
    settings: Settings = websocket.app.state.settings

    try:
        message = await asyncio.wait_for(websocket.receive_json(), timeout=_AUTH_TIMEOUT_SECONDS)
    except TimeoutError:
        logger.info("%s - ws reject auth code=NOT_AUTHENTICATED", addr)
        await websocket.close(code=AUTH_CLOSE_CODE, reason="NOT_AUTHENTICATED")
        return
    except WebSocketDisconnect:
        return

    token, device_tag = _auth_fields(message)
    if token is None:
        logger.info("%s - ws reject auth code=NOT_AUTHENTICATED", addr)
        await websocket.close(code=AUTH_CLOSE_CODE, reason="NOT_AUTHENTICATED")
        return

    db = factory()
    try:
        user = user_from_access_token(db, settings, token)
    except ApiError as error:
        logger.info("%s - ws reject auth code=%s", addr, error.code)
        await websocket.close(code=AUTH_CLOSE_CODE, reason=error.code)
        return
    finally:
        db.close()

    expires_at = _expires_at_from_token(token)
    registration = notifier.connect(websocket, user.id, expires_at, device_tag=device_tag)
    addr = websocket_client_addr(websocket, device_tag=device_tag)
    await websocket.send_json({"type": "auth.ok"})

    try:
        while True:
            message = await websocket.receive_json()
            if _is_expired(registration):
                await websocket.close(code=AUTH_CLOSE_CODE, reason="TOKEN_EXPIRED")
                notifier.disconnect(registration, code=AUTH_CLOSE_CODE, reason="TOKEN_EXPIRED")
                return
            if isinstance(message, dict) and message.get("type") == "auth":
                reject = await _reauth(websocket, registration, message, factory, settings, addr)
                if reject is not None:
                    notifier.disconnect(registration, code=AUTH_CLOSE_CODE, reason=reject)
                    return
                continue
            _apply_registration(notifier, registration, message)
    except WebSocketDisconnect as exc:
        notifier.disconnect(registration, code=exc.code, reason=exc.reason)
    except Exception:
        logger.exception("%s - ws closed on error user=%s", addr, registration.user_id)
        notifier.disconnect(registration)


async def _reauth(
    websocket: WebSocket,
    registration: SocketRegistration,
    message: dict[str, object],
    factory: sessionmaker[Session],
    settings: Settings,
    addr: str,
) -> str | None:
    """Returns an error code when auth fails (socket already closed), else None."""
    token, device_tag = _auth_fields(message)
    if token is None:
        logger.info("%s - ws reject reauth code=NOT_AUTHENTICATED", addr)
        await websocket.close(code=AUTH_CLOSE_CODE, reason="NOT_AUTHENTICATED")
        return "NOT_AUTHENTICATED"

    db = factory()
    try:
        user = user_from_access_token(db, settings, token)
    except ApiError as error:
        logger.info("%s - ws reject reauth code=%s", addr, error.code)
        await websocket.close(code=AUTH_CLOSE_CODE, reason=error.code)
        return error.code
    finally:
        db.close()

    if user.id != registration.user_id:
        logger.info("%s - ws reject reauth code=INVALID_TOKEN", addr)
        await websocket.close(code=AUTH_CLOSE_CODE, reason="INVALID_TOKEN")
        return "INVALID_TOKEN"

    registration.expires_at = _expires_at_from_token(token)
    if device_tag:
        registration.device_tag = device_tag
    await websocket.send_json({"type": "auth.ok"})
    return None


def _auth_fields(message: object) -> tuple[str | None, str]:
    if not isinstance(message, dict) or message.get("type") != "auth":
        return None, ""
    header = message.get("authorization")
    token = None
    if isinstance(header, str):
        scheme, _, value = header.partition(" ")
        if scheme.lower() == "bearer" and value:
            token = value
    raw_tag = message.get("deviceTag")
    device_tag = sanitize_device_tag(raw_tag if isinstance(raw_tag, str) else None)
    return token, device_tag


def _expires_at_from_token(token: str) -> datetime:
    exp = peek_token_exp(token)
    if exp is None:
        return datetime.now(UTC)
    return datetime.fromtimestamp(exp, tz=UTC)


def _is_expired(registration: SocketRegistration) -> bool:
    return datetime.now(UTC) >= registration.expires_at


def _apply_registration(notifier: LikeNotifier, registration: SocketRegistration, message: object) -> None:
    if not isinstance(message, dict):
        return
    scope = message.get("scope")
    if scope == SCOPE_USER_POSTS:
        scope_ids = _scope_ids(message, "userId", "userIds")
    elif scope == SCOPE_POST_COMMENTS:
        scope_ids = _scope_ids(message, "postId", "postIds")
    else:
        return
    if not scope_ids:
        return
    kind = message.get("type")
    if kind == "likes.subscribe":
        notifier.subscribe(registration, scope, scope_ids)
    elif kind == "likes.unsubscribe":
        notifier.unsubscribe(registration, scope, scope_ids)


def _scope_ids(message: dict[str, object], one_key: str, many_key: str) -> list[str]:
    found: list[str] = []
    one = message.get(one_key)
    if isinstance(one, str) and one:
        found.append(one)
    many = message.get(many_key)
    if isinstance(many, list):
        found.extend(item for item in many if isinstance(item, str) and item)
    return found
