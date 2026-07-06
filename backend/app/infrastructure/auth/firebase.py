"""Firebase Admin SDK wrapper — the ONLY place in the backend allowed to
trust a client-asserted identity, and only after cryptographic verification
against Google's public keys. Every other layer works with our own JWTs.
"""

from dataclasses import dataclass

import firebase_admin
from firebase_admin import auth as firebase_auth
from firebase_admin import credentials

from app.core.config import get_settings
from app.core.exceptions import UnauthorizedError
from app.core.logging import get_logger

logger = get_logger(__name__)

_app: firebase_admin.App | None = None


def init_firebase() -> firebase_admin.App:
    """Idempotent Firebase Admin app initializer — safe to call multiple
    times (e.g. once per test) without raising "app already exists"."""
    global _app
    if _app is not None:
        return _app

    settings = get_settings()
    if not settings.firebase_service_account_path:
        raise RuntimeError(
            "FIREBASE_SERVICE_ACCOUNT_PATH is not set. See SETUP.md section 1.7 — "
            "download the service account key from Firebase console and point .env at it."
        )
    cred = credentials.Certificate(settings.firebase_service_account_path)
    _app = firebase_admin.initialize_app(cred)
    return _app


@dataclass(slots=True)
class VerifiedFirebaseIdentity:
    uid: str
    email: str
    email_verified: bool
    provider: str  # "google.com" | "apple.com"
    display_name: str | None
    picture_url: str | None


class FirebaseAuthVerifier:
    """Verifies a client-supplied Firebase ID token. Raises UnauthorizedError
    (never leaks the underlying firebase_admin exception type to callers) on
    any failure — expired token, revoked token, malformed token, wrong
    project audience, etc."""

    def __init__(self) -> None:
        init_firebase()

    def verify(self, id_token: str) -> VerifiedFirebaseIdentity:
        try:
            decoded = firebase_auth.verify_id_token(id_token, check_revoked=True)
        except firebase_auth.ExpiredIdTokenError as exc:
            raise UnauthorizedError("Firebase ID token has expired.", error_code="token_expired") from exc
        except firebase_auth.RevokedIdTokenError as exc:
            raise UnauthorizedError("Firebase ID token has been revoked.", error_code="token_revoked") from exc
        except firebase_auth.InvalidIdTokenError as exc:
            logger.warning("invalid_firebase_token", error=str(exc))
            raise UnauthorizedError("Firebase ID token is invalid.", error_code="invalid_token") from exc
        except Exception as exc:  # noqa: BLE001 - firebase_admin raises a broad set of errors
            logger.error("firebase_verification_failed", exc_info=exc)
            raise UnauthorizedError("Could not verify identity.", error_code="verification_failed") from exc

        firebase_provider = decoded.get("firebase", {}).get("sign_in_provider", "")
        return VerifiedFirebaseIdentity(
            uid=decoded["uid"],
            email=decoded.get("email", ""),
            email_verified=decoded.get("email_verified", False),
            provider=firebase_provider,
            display_name=decoded.get("name"),
            picture_url=decoded.get("picture"),
        )
