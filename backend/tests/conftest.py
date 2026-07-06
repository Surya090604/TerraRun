"""Test-wide fixtures and environment setup.

Sets required environment variables *before* app.core.config is imported
anywhere, so `Settings()` (which requires DATABASE_URL / JWT_SECRET_KEY with
no defaults, correctly, since production must never silently fall back)
doesn't blow up under pytest. These are dummy values — no test in this
suite hits a real Postgres or Firebase project; see test_auth_service.py
for how the auth service is tested against in-memory fakes instead.
"""

import os

os.environ.setdefault("DATABASE_URL", "postgresql+psycopg://test:test@localhost:5432/test")
os.environ.setdefault("JWT_SECRET_KEY", "test-only-secret-do-not-use-in-production")
os.environ.setdefault("REDIS_URL", "redis://localhost:6379/0")
os.environ.setdefault("ENVIRONMENT", "test")

import pytest  # noqa: E402

from app.core.config import get_settings  # noqa: E402

get_settings.cache_clear()


@pytest.fixture(autouse=True, scope="session")
def _clear_settings_cache():
    get_settings.cache_clear()
    yield
    get_settings.cache_clear()
