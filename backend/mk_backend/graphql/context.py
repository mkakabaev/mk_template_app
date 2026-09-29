from fastapi import Depends, Request
from sqlalchemy.orm import Session
from starlette.requests import HTTPConnection
from starlette.websockets import WebSocket
from strawberry.fastapi import BaseContext

from mk_backend.config import Settings
from mk_backend.database import get_db
from mk_backend.deps import get_settings, user_from_access_token
from mk_backend.like_notify import LikeNotifier
from mk_backend.models import User
class GraphQLContext(BaseContext):
    connection_params: dict[str, object] | None = None

    def __init__(self, db: Session, settings: Settings) -> None:
        super().__init__()
        self.db = db
        self.settings = settings

    def notifier(self) -> LikeNotifier:
        connection = self._connection()
        return connection.app.state.like_notifier

    def require_user(self) -> User:
        return user_from_access_token(self.db, self.settings, self._access_token())

    def _connection(self) -> HTTPConnection:
        request = self.request
        if isinstance(request, (Request, WebSocket)):
            return request
        websocket = self.websocket
        if isinstance(websocket, WebSocket):
            return websocket
        raise RuntimeError("GraphQL context has no HTTP connection")

    def _access_token(self) -> str | None:
        request = self.request
        if isinstance(request, Request):
            header = request.headers.get("authorization")
            token = _token_from_authorization_header(header)
            if token is not None:
                return token

        params = self.connection_params
        if isinstance(params, dict):
            for key in ("Authorization", "authorization"):
                value = params.get(key)
                if isinstance(value, str):
                    token = _token_from_authorization_header(value)
                    if token is not None:
                        return token
        return None


def _token_from_authorization_header(header: str | None) -> str | None:
    if header is None:
        return None
    scheme, _, value = header.partition(" ")
    if scheme.lower() == "bearer" and value:
        return value
    return None


async def get_graphql_context(
    db: Session = Depends(get_db),
    settings: Settings = Depends(get_settings),
) -> GraphQLContext:
    return GraphQLContext(db, settings)
