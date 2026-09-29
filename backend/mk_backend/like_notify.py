import asyncio
import json
import logging
from dataclasses import dataclass, field

from fastapi import WebSocket
from sqlalchemy import select
from sqlalchemy.orm import Session, sessionmaker

from mk_backend.likes import like_stats
from mk_backend.models import Comment, Post

SCOPE_USER_POSTS = "userPosts"
SCOPE_POST_COMMENTS = "postComments"
TARGET_POST = "post"
TARGET_COMMENT = "comment"

Scope = tuple[str, str]
Target = tuple[str, str]

logger = logging.getLogger("mk_backend.realtime")


def websocket_client_addr(websocket: WebSocket) -> str:
    """Same `host:port` shape uvicorn uses on WebSocket accept lines."""
    client = websocket.client
    if client is None:
        return "unknown"
    return f"{client.host}:{client.port}"


@dataclass
class SocketRegistration:
    websocket: WebSocket
    user_id: str
    subscriptions: set[Scope] = field(default_factory=set)
    dirty: dict[Target, Scope] = field(default_factory=dict)
    timer: asyncio.TimerHandle | None = None
    open: bool = True


class LikeNotifier:
    def __init__(
        self,
        session_factory: sessionmaker[Session],
        debounce_seconds: float,
        *,
        log_registrations: bool = False,
    ) -> None:
        self._session_factory = session_factory
        self._debounce_seconds = debounce_seconds
        self._log_registrations = log_registrations
        self._sockets: list[SocketRegistration] = []

    def connect(self, websocket: WebSocket, user_id: str) -> SocketRegistration:
        registration = SocketRegistration(websocket=websocket, user_id=user_id)
        self._sockets.append(registration)
        logger.info(
            "%s - ws connect user=%s sockets=%s",
            websocket_client_addr(websocket),
            user_id,
            len(self._sockets),
        )
        return registration

    def disconnect(self, registration: SocketRegistration) -> None:
        registration.open = False
        if registration.timer is not None:
            registration.timer.cancel()
            registration.timer = None
        registration.dirty.clear()
        if registration in self._sockets:
            self._sockets.remove(registration)
        logger.info(
            "%s - ws disconnect user=%s sockets=%s",
            websocket_client_addr(registration.websocket),
            registration.user_id,
            len(self._sockets),
        )
        self._log_registration_table()

    def subscribe(self, registration: SocketRegistration, scope: str, scope_ids: list[str]) -> None:
        if not scope_ids:
            return
        registration.subscriptions.update((scope, scope_id) for scope_id in scope_ids)
        logger.info(
            "%s - ws subscribe user=%s scope=%s ids=%s",
            websocket_client_addr(registration.websocket),
            registration.user_id,
            scope,
            scope_ids,
        )
        self._log_registration_table()
        asyncio.get_running_loop().create_task(self._push_snapshot(registration, scope, list(scope_ids)))

    def unsubscribe(self, registration: SocketRegistration, scope: str, scope_ids: list[str]) -> None:
        if not scope_ids:
            return
        dropped = {(scope, scope_id) for scope_id in scope_ids}
        registration.subscriptions.difference_update(dropped)
        registration.dirty = {target: owner for target, owner in registration.dirty.items() if owner not in dropped}
        logger.info(
            "%s - ws unsubscribe user=%s scope=%s ids=%s",
            websocket_client_addr(registration.websocket),
            registration.user_id,
            scope,
            scope_ids,
        )
        self._log_registration_table()

    async def _push_snapshot(self, registration: SocketRegistration, scope: str, scope_ids: list[str]) -> None:
        active = [scope_id for scope_id in scope_ids if (scope, scope_id) in registration.subscriptions]
        if not registration.open or not active:
            return

        target_type = TARGET_POST if scope == SCOPE_USER_POSTS else TARGET_COMMENT
        db = self._session_factory()
        try:
            rows = _snapshot_rows(db, scope, active)
            stats = like_stats(db, target_type, [target_id for target_id, _owner in rows], registration.user_id)
        finally:
            db.close()

        items: list[dict[str, object]] = []
        for target_id, owner in rows:
            if not registration.open or (scope, owner) not in registration.subscriptions:
                continue
            count, liked = stats.get(target_id, (0, False))
            items.append(
                {
                    "targetType": target_type,
                    "targetId": target_id,
                    "likesCount": count,
                    "likedByMe": liked,
                }
            )
        if not items or not registration.open:
            return
        try:
            await registration.websocket.send_json({"type": "likes.updated", "items": items})
        except Exception:
            logger.exception(
                "%s - ws snapshot failed user=%s",
                websocket_client_addr(registration.websocket),
                registration.user_id,
            )
            self.disconnect(registration)

    def _log_registration_table(self) -> None:
        if not self._log_registrations:
            return
        rows = [
            {
                "userId": registration.user_id,
                "subscriptions": sorted(f"{scope}:{scope_id}" for scope, scope_id in registration.subscriptions),
            }
            for registration in self._sockets
        ]
        logger.info("ws registrations\n%s", json.dumps(rows, indent=2))

    def note(self, scope: str, scope_id: str, target_type: str, target_id: str) -> None:
        loop = asyncio.get_running_loop()
        owner = (scope, scope_id)
        target = (target_type, target_id)
        for registration in self._sockets:
            if not registration.open or owner not in registration.subscriptions:
                continue
            registration.dirty[target] = owner
            self._arm(registration, loop)

    def _arm(self, registration: SocketRegistration, loop: asyncio.AbstractEventLoop) -> None:
        if registration.timer is not None:
            registration.timer.cancel()
        registration.timer = loop.call_later(
            self._debounce_seconds,
            lambda: loop.create_task(self._flush(registration)),
        )

    async def _flush(self, registration: SocketRegistration) -> None:
        registration.timer = None
        if not registration.open or not registration.dirty:
            return

        pending = dict(registration.dirty)
        registration.dirty.clear()
        items: list[dict[str, object]] = []
        db = self._session_factory()
        try:
            by_type: dict[str, list[str]] = {}
            for target_type, target_id in pending:
                owner = pending[(target_type, target_id)]
                if owner not in registration.subscriptions:
                    continue
                by_type.setdefault(target_type, []).append(target_id)
            stats: dict[Target, tuple[int, bool]] = {}
            for target_type, target_ids in by_type.items():
                for target_id, values in like_stats(db, target_type, target_ids, registration.user_id).items():
                    stats[(target_type, target_id)] = values
        finally:
            db.close()

        for target_type, target_id in pending:
            if pending[(target_type, target_id)] not in registration.subscriptions:
                continue
            count, liked = stats.get((target_type, target_id), (0, False))
            items.append(
                {
                    "targetType": target_type,
                    "targetId": target_id,
                    "likesCount": count,
                    "likedByMe": liked,
                }
            )
        if not items or not registration.open:
            return
        logger.info(
            "%s - ws notify user=%s\n%s",
            websocket_client_addr(registration.websocket),
            registration.user_id,
            json.dumps(items, indent=2),
        )
        try:
            await registration.websocket.send_json({"type": "likes.updated", "items": items})
        except Exception:
            logger.exception(
                "%s - ws notify failed user=%s",
                websocket_client_addr(registration.websocket),
                registration.user_id,
            )
            self.disconnect(registration)


def _snapshot_rows(db: Session, scope: str, scope_ids: list[str]) -> list[tuple[str, str]]:
    if scope == SCOPE_USER_POSTS:
        found = db.execute(select(Post.id, Post.user_id).where(Post.user_id.in_(scope_ids)))
    elif scope == SCOPE_POST_COMMENTS:
        found = db.execute(select(Comment.id, Comment.post_id).where(Comment.post_id.in_(scope_ids)))
    else:
        return []
    return [(target_id, owner) for target_id, owner in found]
