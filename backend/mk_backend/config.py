from pathlib import Path

from pydantic import model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

_BACKEND_ROOT = Path(__file__).resolve().parent.parent
_DEFAULT_SQLITE = _BACKEND_ROOT / "data" / "template_app_backend.sqlite"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=_BACKEND_ROOT / ".env", env_file_encoding="utf-8", extra="ignore")

    database_url: str = ""
    jwt_secret: str = "dev-insecure-change-me-not-for-prod"
    access_token_expire_seconds: int = 60 * 60 * 24 * 30
    refresh_token_expire_seconds: int = 60 * 60 * 24 * 30
    credentials_hint_enabled: bool = True
    auth_disabled: bool = False
    seed_user_count: int = 10
    cors_origins: str = "*"
    log_response_body: bool = False
    log_ws_registrations: bool = False
    likes_notify_debounce_seconds: float = 0.3

    @model_validator(mode="after")
    def resolve_database_url(self) -> "Settings":
        if not self.database_url:
            _DEFAULT_SQLITE.parent.mkdir(parents=True, exist_ok=True)
            self.database_url = f"sqlite:///{_DEFAULT_SQLITE}"
        elif self.database_url.startswith("sqlite:///"):
            raw = self.database_url.removeprefix("sqlite:///")
            if raw not in {":memory:", "/:memory:"} and not raw.startswith("/"):
                path = (_BACKEND_ROOT / raw).resolve()
                path.parent.mkdir(parents=True, exist_ok=True)
                self.database_url = f"sqlite:///{path}"
        return self

    @property
    def cors_origin_list(self) -> list[str]:
        if self.cors_origins.strip() == "*":
            return ["*"]
        return [part.strip() for part in self.cors_origins.split(",") if part.strip()]
