from fastapi import Depends, Request
from starlette.requests import HTTPConnection
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.config import Settings
from mk_backend.database import get_db
from mk_backend.models import User
from mk_backend.security import ApiError, decode_access_token

_bearer = HTTPBearer(auto_error=False)


def get_settings(connection: HTTPConnection) -> Settings:
    return connection.app.state.settings


def _first_user(db: Session) -> User | None:
    return db.scalars(select(User).order_by(User.id).limit(1)).first()


def _user_from_valid_token(db: Session, settings: Settings, token: str) -> User:
    user_id = decode_access_token(token, settings.jwt_secret)
    user = db.scalar(select(User).where(User.id == user_id))
    if user is None:
        raise ApiError("INVALID_TOKEN", "Invalid token", 401)
    return user


def user_from_access_token(db: Session, settings: Settings, token: str | None) -> User:
    if settings.auth_disabled:
        if token:
            try:
                return _user_from_valid_token(db, settings, token)
            except ApiError:
                pass
        user = _first_user(db)
        if user is None:
            raise ApiError("NOT_AUTHENTICATED", "Not authenticated", 401)
        return user

    if token is None or token == "":
        raise ApiError("NOT_AUTHENTICATED", "Not authenticated", 401)

    return _user_from_valid_token(db, settings, token)


def get_current_user(
    request: Request,
    creds: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: Session = Depends(get_db),
) -> User:
    token = creds.credentials if creds is not None and creds.scheme.lower() == "bearer" else None
    settings: Settings = request.app.state.settings
    return user_from_access_token(db, settings, token)
