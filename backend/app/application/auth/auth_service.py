"""AuthService — the single use-case entry point for everything
authentication-related. Depends only on abstractions (UserRepository,
SessionRepository, FirebaseAuthVerifier's public interface), so it's fully
unit-testable with in-memory fakes — see tests/test_auth_service.py.
"""

import re
import secrets
import uuid
from datetime import datetime, timedelta, timezone

from app.application.auth.schemas import AuthResult, AuthTokens
from app.core.config import get_settings
from app.core.exceptions import UnauthorizedError
from app.core.security import TokenType, create_access_token, create_refresh_token, decode_token
from app.domain.entities.session import Session
from app.domain.entities.user import AuthProvider, User
from app.domain.repositories.session_repository import SessionRepository
from app.domain.repositories.user_repository import UserRepository
from app.infrastructure.auth.firebase import FirebaseAuthVerifier, VerifiedFirebaseIdentity

_USERNAME_SANITIZE_RE = re.compile(r"[^a-z0-9_]")
_PROVIDER_MAP = {
    "google.com": AuthProvider.GOOGLE,
    "apple.com": AuthProvider.APPLE,
}


class AuthService:
    def __init__(
        self,
        user_repository: UserRepository,
        session_repository: SessionRepository,
        firebase_verifier: FirebaseAuthVerifier,
    ) -> None:
        self._users = user_repository
        self._sessions = session_repository
        self._firebase = firebase_verifier

    async def login_with_firebase_id_token(
        self, id_token: str, *, device_name: str | None, ip_address: str | None
    ) -> AuthResult:
        identity = self._firebase.verify(id_token)
        user, is_new = await self._get_or_create_user(identity)
        tokens = await self._issue_tokens(user, device_name=device_name, ip_address=ip_address)
        return AuthResult(user=user, tokens=tokens, is_new_user=is_new)

    async def refresh_access_token(self, refresh_token: str) -> AuthTokens:
        payload = self._decode_refresh_token(refresh_token)

        session = await self._sessions.get_by_jti(payload.jti)
        if session is None or session.revoked:
            raise UnauthorizedError("Session has been revoked. Please log in again.", error_code="session_revoked")
        if session.expires_at < datetime.now(timezone.utc):
            raise UnauthorizedError("Session has expired. Please log in again.", error_code="session_expired")

        user = await self._users.get_by_id(uuid.UUID(payload.sub))
        if user is None or not user.is_active:
            raise UnauthorizedError("User not found or inactive.", error_code="user_inactive")

        # Rotate: revoke the used refresh token, issue a brand-new pair.
        # Prevents a stolen refresh token from being replayed indefinitely.
        await self._sessions.revoke(payload.jti)
        return await self._issue_tokens(
            user, device_name=session.device_name, ip_address=session.ip_address
        )

    async def logout(self, refresh_token: str) -> None:
        payload = self._decode_refresh_token(refresh_token)
        await self._sessions.revoke(payload.jti)

    async def logout_all_devices(self, user_id: uuid.UUID) -> None:
        await self._sessions.revoke_all_for_user(str(user_id))

    def _decode_refresh_token(self, refresh_token: str):
        try:
            return decode_token(refresh_token, TokenType.REFRESH)
        except Exception as exc:
            raise UnauthorizedError("Invalid refresh token.", error_code="invalid_refresh_token") from exc

    async def _issue_tokens(
        self, user: User, *, device_name: str | None, ip_address: str | None
    ) -> AuthTokens:
        settings = get_settings()
        access_token = create_access_token(str(user.id))
        refresh_token, jti = create_refresh_token(str(user.id))

        await self._sessions.create(
            Session(
                id=uuid.uuid4(),
                user_id=user.id,
                refresh_token_jti=jti,
                device_name=device_name,
                ip_address=ip_address,
                expires_at=datetime.now(timezone.utc) + timedelta(days=settings.refresh_token_expire_days),
                revoked=False,
                last_seen_at=datetime.now(timezone.utc),
            )
        )
        return AuthTokens(access_token=access_token, refresh_token=refresh_token)

    async def _get_or_create_user(self, identity: VerifiedFirebaseIdentity) -> tuple[User, bool]:
        existing = await self._users.get_by_firebase_uid(identity.uid)
        if existing is not None:
            return existing, False

        provider = _PROVIDER_MAP.get(identity.provider, AuthProvider.GOOGLE)
        username = await self._generate_unique_username(identity.email or identity.uid)
        new_user = User.new(
            id=uuid.uuid4(),
            firebase_uid=identity.uid,
            auth_provider=provider,
            email=identity.email,
            username=username,
            display_name=identity.display_name or username,
            avatar_url=identity.picture_url,
        )
        created = await self._users.create(new_user)
        return created, True

    async def _generate_unique_username(self, seed: str) -> str:
        base = _USERNAME_SANITIZE_RE.sub("", seed.split("@")[0].lower())[:20] or "runner"
        candidate = base
        while await self._users.get_by_username(candidate) is not None:
            candidate = f"{base}{secrets.randbelow(9000) + 1000}"
        return candidate
