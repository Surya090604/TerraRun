"""Redis-backed rate limiting via slowapi (a Flask-limiter-style wrapper for
Starlette/FastAPI). Limits are per-client-IP by default; per-user limits on
sensitive endpoints (e.g. run submission) are applied via an explicit
decorator key_func override at the route level.
"""

from slowapi import Limiter
from slowapi.util import get_remote_address

from app.core.config import get_settings

settings = get_settings()

limiter = Limiter(
    key_func=get_remote_address,
    storage_uri=settings.redis_url,
    default_limits=[settings.rate_limit_default],
)


def key_by_user_id(request) -> str:  # noqa: ANN001 - slowapi's key_func signature
    """Rate-limit key that falls back to IP if the request isn't authenticated
    yet (e.g. the login endpoint itself)."""
    user = getattr(request.state, "user_id", None)
    return str(user) if user else get_remote_address(request)
