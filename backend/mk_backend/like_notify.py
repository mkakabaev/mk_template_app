import asyncio
import json
import logging
from collections.abc import AsyncIterator
from dataclasses import dataclass, field
from datetime import UTC, datetime
from typing import Any

from fastapi import WebSocket
from sqlalchemy import select
from sqlalchemy.orm import Session, sessionmaker

from mk_backend.access_log import labeled_client_addr, sanitize_device_tag
from mk_backend.likes import like_stats
from mk_backend.models import Comment, Post

SCOPE_USER_POSTS = "userPosts"
SCOPE_POST_COMMENTS = "postComments"
TARGET_POST = "post"
TARGET_COMMENT = "comment"
AUTH_CLOSE_CODE = 4001

Scope = tuple[str, str]
Target = tuple[str, str]
LikeEventPayload = dict[str, Any]

logger = logging.getLogger("mk_backend.realtime")


def websocket_client_addr(websocket: WebSocket, device_tag: str | None = None) -> str:
    """`host:port`, plus ` [tag]` from auth `deviceTag` or upgrade `X-Device-Tag`."""
    client = websocket.client
    if client is None:
        addr = "unknown"
    else:
        addr = f"{client.host}:{client.port}"
    raw = device_tag if device_tag is not None else websocket.headers.get("x-device-tag")
    return labeled_client_addr(addr, sanitize_device_tag(raw))


def _registration_addr(registration: "SocketRegistration") -> str:
    return websocket_client_addr(registration.websocket, device_tag=registration.device_tag)


@dataclass
class SocketRegistration:
    websocket: WebSocket
    user_id: str
    expires_at: datetime
    device_tag: str = ""
    subscriptions: set[Scope] = field(default_factory=set)
    dirty: dict[Target, Scope] = field(default_factory=dict)
    timer: asyncio.TimerHandle | None = None
    open: bool = True


@dataclass
class StreamRegistration:
    user_id: str
    scope: Scope
    queue: asyncio.Queue[LikeEventPayload | None] = field(default_factory=asyncio.Queue)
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
        self._streams: list[StreamRegistration] = []

    def connect(
        self,
        websocket: WebSocket,
        user_id: str,
        expires_at: datetime,
        *,
        device_tag: str = "",
    ) -> SocketRegistration:
        registration = SocketRegistration(
            websocket=websocket,
            user_id=user_id,
            expires_at=expires_at,
            device_tag=device_tag,
        )
        self._sockets.append(registration)
        logger.info(
            "%s - ws connect user=%s sockets=%s",
            _registration_addr(registration),
            user_id,
            len(self._sockets),
        )
        return registration

    def disconnect(self, registration: SocketRegistration, *, code: int | None = None, reason: str | None = None) -> None:
        registration.open = False
        if registration.timer is not None:
            registration.timer.cancel()
            registration.timer = None
        registration.dirty.clear()
        if registration in self._sockets:
            self._sockets.remove(registration)
        logger.info(
            "%s - ws disconnect user=%s code=%s reason=%s sockets=%s",
            _registration_addr(registration),
            registration.user_id,
            "-" if code is None else code,
            reason or "-",
            len(self._sockets),
        )
        self._log_registration_table()

    async def close_expired(self) -> int:
        now = datetime.now(UTC)
        closed = 0
        for registration in list(self._sockets):
            if not registration.open or registration.expires_at > now:
                continue
            closed += 1
            try:
                await registration.websocket.close(code=AUTH_CLOSE_CODE, reason="TOKEN_EXPIRED")
            except Exception:
                logger.exception("%s - ws expiry close failed user=%s", _registration_addr(registration), registration.user_id)
            self.disconnect(registration, code=AUTH_CLOSE_CODE, reason="TOKEN_EXPIRED")
        return closed

    def subscribe(self, registration: SocketRegistration, scope: str, scope_ids: list[str]) -> None:
        if not scope_ids:
            return
        registration.subscriptions.update((scope, scope_id) for scope_id in scope_ids)
        logger.info(
            "%s - ws subscribe user=%s scope=%s ids=%s",
            _registration_addr(registration),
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
            _registration_addr(registration),
            registration.user_id,
            scope,
            scope_ids,
        )
        self._log_registration_table()

    async def stream_likes(self, user_id: str, scope: str, scope_id: str) -> AsyncIterator[LikeEventPayload]:
        registration = StreamRegistration(user_id=user_id, scope=(scope, scope_id))
        self._streams.append(registration)
        logger.info("graphql subscribe user=%s scope=%s id=%s streams=%s", user_id, scope, scope_id, len(self._streams))
        try:
            for item in self._snapshot_items(registration.user_id, scope, [scope_id]):
                if not registration.open:
                    return
                yield item
            while registration.open:
                item = await registration.queue.get()
                if item is None:
                    break
                yield item
        finally:
            self._disconnect_stream(registration)

    def _disconnect_stream(self, registration: StreamRegistration) -> None:
        registration.open = False
        if registration.timer is not None:
            registration.timer.cancel()
            registration.timer = None
        registration.dirty.clear()
        if registration in self._streams:
            self._streams.remove(registration)
        try:
            registration.queue.put_nowait(None)
        except asyncio.QueueFull:
            pass
        logger.info(
            "graphql unsubscribe user=%s scope=%s streams=%s",
            registration.user_id,
            registration.scope,
            len(self._streams),
        )

    async def _push_snapshot(self, registration: SocketRegistration, scope: str, scope_ids: list[str]) -> None:
        active = [scope_id for scope_id in scope_ids if (scope, scope_id) in registration.subscriptions]
        if not registration.open or not active:
            return

        items = self._snapshot_items(registration.user_id, scope, active)
        if not items or not registration.open:
            return
        try:
            await registration.websocket.send_json({"type": "likes.updated", "items": items})
        except Exception:
            logger.exception(
                "%s - ws snapshot failed user=%s",
                _registration_addr(registration),
                registration.user_id,
            )
            self.disconnect(registration)

    def _snapshot_items(self, user_id: str, scope: str, scope_ids: list[str]) -> list[LikeEventPayload]:
        target_type = TARGET_POST if scope == SCOPE_USER_POSTS else TARGET_COMMENT
        db = self._session_factory()
        try:
            rows = _snapshot_rows(db, scope, scope_ids)
            stats = like_stats(db, target_type, [target_id for target_id, _owner in rows], user_id)
        finally:
            db.close()

        items: list[LikeEventPayload] = []
        for target_id, owner in rows:
            if scope == SCOPE_USER_POSTS and owner not in scope_ids:
                continue
            if scope == SCOPE_POST_COMMENTS and owner not in scope_ids:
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
        return items

    def _log_registration_table(self) -> None:
        if not self._log_registrations:
            return
        rows = [
            {
                "clientAddr": _registration_addr(registration),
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
            self._arm_socket(registration, loop)
        for registration in self._streams:
            if not registration.open or registration.scope != owner:
                continue
            registration.dirty[target] = owner
            self._arm_stream(registration, loop)

    def _arm_socket(self, registration: SocketRegistration, loop: asyncio.AbstractEventLoop) -> None:
        if registration.timer is not None:
            registration.timer.cancel()
        registration.timer = loop.call_later(
            self._debounce_seconds,
            lambda: loop.create_task(self._flush_socket(registration)),
        )

    def _arm_stream(self, registration: StreamRegistration, loop: asyncio.AbstractEventLoop) -> None:
        if registration.timer is not None:
            registration.timer.cancel()
        registration.timer = loop.call_later(
            self._debounce_seconds,
            lambda: loop.create_task(self._flush_stream(registration)),
        )

    async def _flush_socket(self, registration: SocketRegistration) -> None:
        registration.timer = None
        if not registration.open or not registration.dirty:
            return

        items = self._flush_items(registration.user_id, registration.subscriptions, registration.dirty)
        registration.dirty.clear()
        if not items or not registration.open:
            return
        logger.info(
            "%s - ws notify user=%s\n%s",
            _registration_addr(registration),
            registration.user_id,
            json.dumps(items, indent=2),
        )
        try:
            await registration.websocket.send_json({"type": "likes.updated", "items": items})
        except Exception:
            logger.exception(
                "%s - ws notify failed user=%s",
                _registration_addr(registration),
                registration.user_id,
            )
            self.disconnect(registration)

    async def _flush_stream(self, registration: StreamRegistration) -> None:
        registration.timer = None
        if not registration.open or not registration.dirty:
            return

        items = self._flush_items(registration.user_id, {registration.scope}, registration.dirty)
        registration.dirty.clear()
        if not items or not registration.open:
            return
        for item in items:
            if not registration.open:
                return
            await registration.queue.put(item)

    def _flush_items(
        self,
        user_id: str,
        subscriptions: set[Scope],
        pending: dict[Target, Scope],
    ) -> list[LikeEventPayload]:
        items: list[LikeEventPayload] = []
        db = self._session_factory()
        try:
            by_type: dict[str, list[str]] = {}
            for target_type, target_id in pending:
                owner = pending[(target_type, target_id)]
                if owner not in subscriptions:
                    continue
                by_type.setdefault(target_type, []).append(target_id)
            stats: dict[Target, tuple[int, bool]] = {}
            for target_type, target_ids in by_type.items():
                for target_id, values in like_stats(db, target_type, target_ids, user_id).items():
                    stats[(target_type, target_id)] = values
        finally:
            db.close()

        for target_type, target_id in pending:
            if pending[(target_type, target_id)] not in subscriptions:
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
        return items


def _snapshot_rows(db: Session, scope: str, scope_ids: list[str]) -> list[tuple[str, str]]:
    if scope == SCOPE_USER_POSTS:
        found = db.execute(select(Post.id, Post.user_id).where(Post.user_id.in_(scope_ids)))
    elif scope == SCOPE_POST_COMMENTS:
        found = db.execute(select(Comment.id, Comment.post_id).where(Comment.post_id.in_(scope_ids)))
    else:
        return []
    return [(target_id, owner) for target_id, owner in found]
