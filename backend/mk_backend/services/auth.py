import random
import re

from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.config import Settings
from mk_backend.content import provision_user_content
from mk_backend.models import User
from mk_backend.schemas.auth import CredentialsHintOut, TokenResponse
from mk_backend.security import ApiError, decode_refresh_token, hash_password, issue_token_pair, verify_password

_USERNAME_RE = re.compile(r"^[A-Za-z0-9_.]+$")
_PASSWORD_RE = re.compile(r"^[A-Za-z0-9_.]+$")


def token_response(user: User, settings: Settings, expires_in_seconds: int | None) -> TokenResponse:
    cap = settings.access_token_expire_seconds
    if expires_in_seconds is None:
        seconds = cap
    elif expires_in_seconds < 1:
        raise ApiError("INVALID_EXPIRES_IN", "expiresInSeconds must be at least 1", 400)
    else:
        seconds = min(expires_in_seconds, cap)
    access, refresh = issue_token_pair(user.id, settings, seconds)
    return TokenResponse(id=user.id, username=user.username, access_token=access, refresh_token=refresh)


def login(
    db: Session,
    settings: Settings,
    username: str,
    password: str,
    expires_in_seconds: int | None,
) -> TokenResponse:
    user = db.scalar(select(User).where(User.username == username))
    if user is None or not verify_password(password, user.password_hash):
        raise ApiError("INVALID_CREDENTIALS", "Invalid username or password", 401)
    return token_response(user, settings, expires_in_seconds)


def refresh(db: Session, settings: Settings, refresh_token: str, expires_in_seconds: int | None) -> TokenResponse:
    user_id = decode_refresh_token(refresh_token, settings.jwt_secret)
    user = db.scalar(select(User).where(User.id == user_id))
    if user is None:
        raise ApiError("INVALID_TOKEN", "Invalid token", 401)
    return token_response(user, settings, expires_in_seconds)


def register(
    db: Session,
    settings: Settings,
    username: str,
    password: str,
    first_name: str | None,
    last_name: str | None,
) -> TokenResponse:
    if not _USERNAME_RE.fullmatch(username) or len(username) < 3:
        raise ApiError(
            "INVALID_USERNAME",
            "Username must be at least 3 characters and may contain only letters, numbers, underscores, and periods.",
            400,
        )
    if not _PASSWORD_RE.fullmatch(password) or len(password) < 6:
        raise ApiError(
            "INVALID_PASSWORD",
            "Password must be at least 6 characters and may contain only letters, numbers, underscores, and periods.",
            400,
        )
    existing = db.scalar(select(User).where(User.username == username))
    if existing is not None:
        raise ApiError("USERNAME_TAKEN", "Username is already taken", 409)

    user = User(
        username=username,
        password_hash=hash_password(password),
        first_name=first_name or "",
        last_name=last_name or "",
        image=f"https://i.pravatar.cc/256?u={username}",
        is_seeded=False,
        seed_password=None,
    )
    db.add(user)
    db.flush()
    provision_user_content(db, user)
    return token_response(user, settings, None)


def credentials_hint(db: Session, settings: Settings) -> CredentialsHintOut:
    if not settings.credentials_hint_enabled:
        raise ApiError("CREDENTIALS_HINT_DISABLED", "Credentials hint is disabled", 404)

    seeded = db.scalars(select(User).where(User.is_seeded.is_(True), User.seed_password.is_not(None))).all()
    if not seeded:
        raise ApiError("CREDENTIALS_HINT_UNAVAILABLE", "No credentials hint available", 404)

    user = random.choice(seeded)
    assert user.seed_password is not None
    return CredentialsHintOut(username=user.username, password=user.seed_password)
