from collections.abc import Generator

import pytest
from fastapi.testclient import TestClient

from mk_backend.config import Settings
from mk_backend.main import create_app


@pytest.fixture()
def client(tmp_path) -> Generator[TestClient, None, None]:
    settings = Settings(
        database_url=f"sqlite:///{tmp_path / 'test.db'}",
        jwt_secret="test-secret-test-secret-test-secret",
        access_token_expire_seconds=3600,
        refresh_token_expire_seconds=7 * 24 * 60 * 60,
        credentials_hint_enabled=True,
        seed_user_count=3,
        cors_origins="*",
        likes_notify_debounce_seconds=0.25,
    )
    app = create_app(settings)
    with TestClient(app) as test_client:
        yield test_client
