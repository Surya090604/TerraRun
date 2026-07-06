"""JWT issuance and verification for TerraRun's own session tokens.

Firebase ID tokens (verified separately in
`app.infrastructure.auth.firebase.FirebaseAuthVerifier`) are only used once,
at login, to prove the user's identity to *us*. After that, the client talks
to our API using TerraRun-issued access/refresh JWTs so we control expiry,
revocation, and payload shape independent of Firebase.
"""

import uuid
from datetime import datetime, timedelta, timezone
from enum import StrEnum
from typing import Any

from jose import JWTError, jwt
from pydantic import BaseModel

from app.core.config import get_settings


class TokenType(StrEnum):
    ACCESS = "access"
    REFRESH = "refresh"


class TokenPayload(BaseModel):
    sub: str  # user id
    type: TokenType
    jti: str  # unique token id, used for refresh-token revocation lookups
    exp: datetime
    iat: datetime


class InvalidTokenError(Exception):
    """Raised when a token is malformed, expired, or has the wrong type."""


def _create_token(subject: str, token_type: TokenType, expires_delta: timedelta) -> tuple[str, str]:
    settings = get_settings()
    now = datetime.now(timezone.utc)
    jti = str(uuid.uuid4())
    # Encode iat/exp as integer unix timestamps explicitly rather than
    # relying on the JWT library to serialize datetime objects — this is
    # what makes the claims portable across JWT libraries/implementations.
    # `TokenPayload` (a Pydantic model) parses these back into `datetime`
    # automatically on decode.
    payload: dict[str, Any] = {
        "sub": subject,
        "type": token_type.value,
        "jti": jti,
        "iat": int(now.timestamp()),
        "exp": int((now + expires_delta).timestamp()),
    }
    token = jwt.encode(payload, settings.jwt_secret_key, algorithm=settings.jwt_algorithm)
    return token, jti


def create_access_token(user_id: str) -> str:
    settings = get_settings()
    token, _ = _create_token(
        user_id, TokenType.ACCESS, timedelta(minutes=settings.access_token_expire_minutes)
    )
    return token


def create_refresh_token(user_id: str) -> tuple[str, str]:
    """Returns (token, jti). The caller persists `jti` in `sessions` so it can
    be revoked (logout, "log out of all devices") independent of expiry."""
    settings = get_settings()
    return _create_token(user_id, TokenType.REFRESH, timedelta(days=settings.refresh_token_expire_days))


def decode_token(token: str, expected_type: TokenType) -> TokenPayload:
    settings = get_settings()
    try:
        raw = jwt.decode(token, settings.jwt_secret_key, algorithms=[settings.jwt_algorithm])
    except JWTError as exc:
        raise InvalidTokenError(str(exc)) from exc

    payload = TokenPayload.model_validate(raw)
    if payload.type != expected_type:
        raise InvalidTokenError(f"expected token type {expected_type}, got {payload.type}")
    return payload
