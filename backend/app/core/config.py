"""Centralized application configuration, loaded from environment variables.

Every setting the app needs lives here so there is exactly one place to look
when configuring a new environment (dev / staging / prod).
"""

from functools import lru_cache

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    # --- App ---
    app_name: str = "TerraRun API"
    environment: str = Field(default="development")
    api_v1_prefix: str = "/v1"
    log_level: str = "INFO"

    # --- Database ---
    database_url: str

    # --- Redis ---
    redis_url: str = "redis://localhost:6379/0"

    # --- JWT ---
    jwt_secret_key: str
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 15
    refresh_token_expire_days: int = 30

    # --- Firebase ---
    firebase_service_account_path: str | None = None

    # --- CORS ---
    cors_origins: list[str] = ["http://localhost:3000"]

    # --- Rate limiting ---
    rate_limit_default: str = "100/minute"

    # --- Monitoring ---
    sentry_dsn: str | None = None

    @property
    def is_production(self) -> bool:
        return self.environment.lower() == "production"


@lru_cache
def get_settings() -> Settings:
    """Cached settings accessor — import this, not Settings() directly, so the
    env is parsed exactly once per process."""
    return Settings()
