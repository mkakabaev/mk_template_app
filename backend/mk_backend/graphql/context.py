from fastapi import Depends, Request
from sqlalchemy.orm import Session
from strawberry.fastapi import BaseContext

from mk_backend.config import Settings
from mk_backend.database import get_db
from mk_backend.deps import get_settings, user_from_access_token
from mk_backend.like_notify import LikeNotifier
from mk_backend.models import User


class GraphQLContext(BaseContext):
    def __init__(self, db: Session, settings: Settings) -> None:
        super().__init__()
        self.db = db
        self.settings = settings

    def notifier(self) -> LikeNotifier:
        request = self.request
        assert isinstance(request, Request)
        return request.app.state.like_notifier

    def require_user(self) -> User:
        request = self.request
        assert isinstance(request, Request)
        header = request.headers.get("authorization")
        token = None
        if header:
            scheme, _, value = header.partition(" ")
            if scheme.lower() == "bearer":
                token = value
        return user_from_access_token(self.db, self.settings, token)


async def get_graphql_context(
    db: Session = Depends(get_db),
    settings: Settings = Depends(get_settings),
) -> GraphQLContext:
    return GraphQLContext(db, settings)
