import random
import re

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.config import Settings
from mk_backend.content import provision_user_content
from mk_backend.database import get_db
from mk_backend.deps import get_settings
from mk_backend.models import User
from mk_backend.schemas.auth import CredentialsHintOut, LoginRequest, RegisterRequest, TokenResponse
from mk_backend.security import ApiError, hash_password, issue_token_pair, verify_password

router = APIRouter(prefix="/auth", tags=["auth"])

_USERNAME_RE = re.compile(r"^[A-Za-z0-9_.]+$")
_PASSWORD_RE = re.compile(r"^[A-Za-z0-9_.]+$")


def _token_response(user: User, settings: Settings, expires_in_mins: int | None) -> TokenResponse:
    cap = settings.access_token_expire_minutes
    if expires_in_mins is None:
        minutes = cap
    elif expires_in_mins < 1:
        raise ApiError("INVALID_EXPIRES_IN", "expiresInMins must be at least 1", 400)
    else:
        minutes = min(expires_in_mins, cap)
    access, refresh = issue_token_pair(user.id, settings, minutes)
    return TokenResponse(id=user.id, username=user.username, access_token=access, refresh_token=refresh)


@router.post("/login", response_model=TokenResponse)
def login(body: LoginRequest, db: Session = Depends(get_db), settings: Settings = Depends(get_settings)) -> TokenResponse:
    user = db.scalar(select(User).where(User.username == body.username))
    if user is None or not verify_password(body.password, user.password_hash):
        raise ApiError("INVALID_CREDENTIALS", "Invalid username or password", 401)
    return _token_response(user, settings, body.expires_in_mins)


@router.post("/register", response_model=TokenResponse, status_code=201)
def register(
    body: RegisterRequest,
    db: Session = Depends(get_db),
    settings: Settings = Depends(get_settings),
) -> TokenResponse:
    if not _USERNAME_RE.fullmatch(body.username) or len(body.username) < 3:
        raise ApiError(
            "INVALID_USERNAME",
            "Username must be at least 3 characters and may contain only letters, numbers, underscores, and periods.",
            400,
        )
    if not _PASSWORD_RE.fullmatch(body.password) or len(body.password) < 6:
        raise ApiError(
            "INVALID_PASSWORD",
            "Password must be at least 6 characters and may contain only letters, numbers, underscores, and periods.",
            400,
        )
    existing = db.scalar(select(User).where(User.username == body.username))
    if existing is not None:
        raise ApiError("USERNAME_TAKEN", "Username is already taken", 409)

    user = User(
        username=body.username,
        password_hash=hash_password(body.password),
        first_name=body.first_name or "",
        last_name=body.last_name or "",
        image=f"https://i.pravatar.cc/256?u={body.username}",
        is_seeded=False,
        seed_password=None,
    )
    db.add(user)
    db.flush()
    provision_user_content(db, user)
    return _token_response(user, settings, None)


@router.get("/credentials-hint", response_model=CredentialsHintOut)
def credentials_hint(db: Session = Depends(get_db), settings: Settings = Depends(get_settings)) -> CredentialsHintOut:
    if not settings.credentials_hint_enabled:
        raise ApiError("CREDENTIALS_HINT_DISABLED", "Credentials hint is disabled", 404)

    seeded = db.scalars(select(User).where(User.is_seeded.is_(True), User.seed_password.is_not(None))).all()
    if not seeded:
        raise ApiError("CREDENTIALS_HINT_UNAVAILABLE", "No credentials hint available", 404)

    user = random.choice(seeded)
    assert user.seed_password is not None
    return CredentialsHintOut(username=user.username, password=user.seed_password)
