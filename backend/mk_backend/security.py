from datetime import UTC, datetime, timedelta
from typing import Literal
from uuid import uuid4

import bcrypt
import jwt

from mk_backend.config import Settings

TOKEN_TYPE_ACCESS = "access"
TOKEN_TYPE_REFRESH = "refresh"


class ApiError(Exception):
    def __init__(self, code: str, message: str, status_code: int) -> None:
        super().__init__(message)
        self.code = code
        self.message = message
        self.status_code = status_code


def hash_password(plain: str) -> str:
    return bcrypt.hashpw(plain.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def verify_password(plain: str, hashed: str) -> bool:
    try:
        return bcrypt.checkpw(plain.encode("utf-8"), hashed.encode("utf-8"))
    except ValueError:
        return False


def create_token(
    user_id: int,
    typ: Literal["access", "refresh"],
    secret: str,
    expires_delta: timedelta,
) -> str:
    now = datetime.now(UTC)
    payload = {
        "sub": str(user_id),
        "exp": now + expires_delta,
        "iat": now,
        "jti": str(uuid4()),
        "typ": typ,
    }
    return jwt.encode(payload, secret, algorithm="HS256")


def issue_token_pair(user_id: int, settings: Settings, access_expire_seconds: int) -> tuple[str, str]:
    access = create_token(
        user_id,
        TOKEN_TYPE_ACCESS,
        settings.jwt_secret,
        timedelta(seconds=access_expire_seconds),
    )
    refresh = create_token(
        user_id,
        TOKEN_TYPE_REFRESH,
        settings.jwt_secret,
        timedelta(seconds=settings.refresh_token_expire_seconds),
    )
    return access, refresh


def decode_access_token(token: str, secret: str) -> int:
    return _decode_typed_token(token, secret, TOKEN_TYPE_ACCESS)


def decode_refresh_token(token: str, secret: str) -> int:
    return _decode_typed_token(token, secret, TOKEN_TYPE_REFRESH)


def peek_token_exp(token: str) -> int | None:
    """Read `exp` without verifying the signature — debug / access-log only."""
    try:
        payload = jwt.decode(token, options={"verify_signature": False, "verify_exp": False}, algorithms=["HS256"])
    except jwt.InvalidTokenError:
        return None
    exp = payload.get("exp")
    if isinstance(exp, (int, float)):
        return int(exp)
    return None


def _decode_typed_token(token: str, secret: str, expected_typ: str) -> int:
    try:
        payload = jwt.decode(token, secret, algorithms=["HS256"])
    except jwt.ExpiredSignatureError as exc:
        raise ApiError("TOKEN_EXPIRED", "Token expired", 401) from exc
    except jwt.InvalidTokenError as exc:
        raise ApiError("INVALID_TOKEN", "Invalid token", 401) from exc

    if payload.get("typ") != expected_typ:
        raise ApiError("INVALID_TOKEN", "Invalid token", 401)

    sub = payload.get("sub")
    try:
        return int(sub)
    except (TypeError, ValueError) as exc:
        raise ApiError("INVALID_TOKEN", "Invalid token", 401) from exc
