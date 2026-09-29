from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from mk_backend.database import get_db
from mk_backend.deps import get_settings
from mk_backend.schemas.auth import CredentialsHintOut, LoginRequest, RefreshRequest, RegisterRequest, TokenResponse
from mk_backend.services import auth as auth_service
from mk_backend.config import Settings

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/login", response_model=TokenResponse)
def login(body: LoginRequest, db: Session = Depends(get_db), settings: Settings = Depends(get_settings)) -> TokenResponse:
    return auth_service.login(db, settings, body.username, body.password, body.expires_in_seconds)


@router.post("/refresh", response_model=TokenResponse)
def refresh(body: RefreshRequest, db: Session = Depends(get_db), settings: Settings = Depends(get_settings)) -> TokenResponse:
    return auth_service.refresh(db, settings, body.refresh_token, body.expires_in_seconds)


@router.post("/register", response_model=TokenResponse, status_code=201)
def register(
    body: RegisterRequest,
    db: Session = Depends(get_db),
    settings: Settings = Depends(get_settings),
) -> TokenResponse:
    return auth_service.register(db, settings, body.username, body.password, body.first_name, body.last_name)


@router.get("/credentials-hint", response_model=CredentialsHintOut)
def credentials_hint(db: Session = Depends(get_db), settings: Settings = Depends(get_settings)) -> CredentialsHintOut:
    return auth_service.credentials_hint(db, settings)
