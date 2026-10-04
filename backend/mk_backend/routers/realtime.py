import logging

from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from sqlalchemy.orm import Session

from mk_backend.deps import user_from_access_token
from mk_backend.like_notify import SCOPE_POST_COMMENTS, SCOPE_USER_POSTS, LikeNotifier, SocketRegistration, websocket_client_addr
from mk_backend.security import ApiError

router = APIRouter(tags=["realtime"])
logger = logging.getLogger("mk_backend.realtime")


def _user_id_from_header(websocket: WebSocket, db: Session) -> str:
    header = websocket.headers.get("authorization")
    token = None
    if header is not None:
        scheme, _, value = header.partition(" ")
        if scheme.lower() == "bearer" and value:
            token = value
    settings = websocket.app.state.settings
    return user_from_access_token(db, settings, token).id


@router.websocket("/ws")
async def likes_socket(websocket: WebSocket) -> None:
    addr = websocket_client_addr(websocket)
    logger.info("%s - ws connecting", addr)
    factory = websocket.app.state.session_factory
    db = factory()
    try:
        user_id = _user_id_from_header(websocket, db)
    except ApiError as error:
        logger.info("%s - ws reject handshake code=%s", addr, error.code)
        # Accept before close so the client receives 1008. Closing first is only a failed HTTP upgrade.
        await websocket.accept()
        await websocket.close(code=1008, reason=error.code)
        return
    finally:
        db.close()

    await websocket.accept()
    notifier: LikeNotifier = websocket.app.state.like_notifier
    registration = notifier.connect(websocket, user_id)
    try:
        while True:
            message = await websocket.receive_json()
            _apply_registration(notifier, registration, message)
    except WebSocketDisconnect as exc:
        notifier.disconnect(registration, code=exc.code, reason=exc.reason)
    except Exception:
        logger.exception("%s - ws closed on error user=%s", addr, user_id)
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
