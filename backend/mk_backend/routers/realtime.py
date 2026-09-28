import logging

from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.like_notify import SCOPE_POST_COMMENTS, SCOPE_USER_POSTS, LikeNotifier, SocketRegistration
from mk_backend.models import User
from mk_backend.security import ApiError, decode_access_token

router = APIRouter(tags=["realtime"])
logger = logging.getLogger("mk_backend.realtime")


def _user_id_from_header(websocket: WebSocket, db: Session) -> str | None:
    header = websocket.headers.get("authorization")
    if header is None:
        return None
    scheme, _, token = header.partition(" ")
    if scheme.lower() != "bearer" or not token:
        return None
    settings = websocket.app.state.settings
    try:
        user_id = decode_access_token(token, settings.jwt_secret)
    except ApiError:
        return None
    user = db.scalar(select(User).where(User.id == user_id))
    if user is None:
        return None
    return user.id


@router.websocket("/ws")
async def likes_socket(websocket: WebSocket) -> None:
    factory = websocket.app.state.session_factory
    db = factory()
    try:
        user_id = _user_id_from_header(websocket, db)
    finally:
        db.close()
    if user_id is None:
        logger.info("ws reject handshake")
        # Accept before close so the client receives 1008. Closing first is only a failed HTTP upgrade.
        await websocket.accept()
        await websocket.close(code=1008)
        return

    await websocket.accept()
    notifier: LikeNotifier = websocket.app.state.like_notifier
    registration = notifier.connect(websocket, user_id)
    try:
        while True:
            message = await websocket.receive_json()
            _apply_registration(notifier, registration, message)
    except WebSocketDisconnect:
        notifier.disconnect(registration)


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
