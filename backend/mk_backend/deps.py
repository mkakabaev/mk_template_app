from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.config import Settings
from mk_backend.database import get_db
from mk_backend.models import User
from mk_backend.security import ApiError, decode_access_token

_bearer = HTTPBearer(auto_error=False)


def get_settings(request: Request) -> Settings:
    return request.app.state.settings


def get_current_user(
    request: Request,
    creds: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: Session = Depends(get_db),
) -> User:
    if creds is None or creds.scheme.lower() != "bearer":
        raise ApiError("NOT_AUTHENTICATED", "Not authenticated", 401)

    settings: Settings = request.app.state.settings
    user_id = decode_access_token(creds.credentials, settings.jwt_secret)
    user = db.scalar(select(User).where(User.id == user_id))
    if user is None:
        raise ApiError("INVALID_TOKEN", "Invalid token", 401)
    return user
