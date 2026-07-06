"""Unit tests for AuthService against in-memory fakes — no database, no
Firebase project required. This is exactly the payoff of depending on
abstractions (UserRepository/SessionRepository/verifier) rather than
concrete infrastructure in the application layer.
"""

import uuid
from datetime import datetime, timezone

import pytest

from app.application.auth.auth_service import AuthService
from app.core.exceptions import UnauthorizedError
from app.domain.entities.session import Session
from app.domain.entities.user import User
from app.domain.repositories.session_repository import SessionRepository
from app.domain.repositories.user_repository import UserRepository
from app.infrastructure.auth.firebase import VerifiedFirebaseIdentity


class InMemoryUserRepository(UserRepository):
    def __init__(self) -> None:
        self._by_id: dict[uuid.UUID, User] = {}

    async def get_by_id(self, user_id):
        return self._by_id.get(user_id)

    async def get_by_firebase_uid(self, firebase_uid):
        return next((u for u in self._by_id.values() if u.firebase_uid == firebase_uid), None)

    async def get_by_username(self, username):
        return next((u for u in self._by_id.values() if u.username == username), None)

    async def create(self, user):
        self._by_id[user.id] = user
        return user

    async def update(self, user):
        self._by_id[user.id] = user
        return user


class InMemorySessionRepository(SessionRepository):
    def __init__(self) -> None:
        self._by_jti: dict[str, Session] = {}

    async def create(self, session):
        self._by_jti[session.refresh_token_jti] = session
        return session

    async def get_by_jti(self, jti):
        return self._by_jti.get(jti)

    async def revoke(self, jti):
        if jti in self._by_jti:
            self._by_jti[jti].revoked = True

    async def revoke_all_for_user(self, user_id):
        for s in self._by_jti.values():
            if str(s.user_id) == str(user_id):
                s.revoked = True

    async def touch(self, jti):
        if jti in self._by_jti:
            self._by_jti[jti].last_seen_at = datetime.now(timezone.utc)


class FakeFirebaseVerifier:
    """Stands in for FirebaseAuthVerifier. Maps a fake "id_token" string
    directly to a canned identity instead of calling out to Google."""

    def __init__(self, identity: VerifiedFirebaseIdentity) -> None:
        self._identity = identity

    def verify(self, id_token: str) -> VerifiedFirebaseIdentity:
        if id_token != "valid-token":
            raise UnauthorizedError("bad token")
        return self._identity


@pytest.fixture
def identity() -> VerifiedFirebaseIdentity:
    return VerifiedFirebaseIdentity(
        uid="firebase-uid-123",
        email="jane.runner@example.com",
        email_verified=True,
        provider="google.com",
        display_name="Jane Runner",
        picture_url="https://example.com/avatar.png",
    )


@pytest.fixture
def auth_service(identity):
    return AuthService(
        user_repository=InMemoryUserRepository(),
        session_repository=InMemorySessionRepository(),
        firebase_verifier=FakeFirebaseVerifier(identity),
    )


@pytest.mark.asyncio
async def test_login_creates_new_user_on_first_login(auth_service):
    result = await auth_service.login_with_firebase_id_token(
        "valid-token", device_name="Test Device", ip_address="127.0.0.1"
    )

    assert result.is_new_user is True
    assert result.user.email == "jane.runner@example.com"
    assert result.user.level == 1
    assert result.user.xp == 0
    assert result.tokens.access_token
    assert result.tokens.refresh_token


@pytest.mark.asyncio
async def test_login_returns_existing_user_on_second_login(auth_service):
    first = await auth_service.login_with_firebase_id_token("valid-token", device_name=None, ip_address=None)
    second = await auth_service.login_with_firebase_id_token("valid-token", device_name=None, ip_address=None)

    assert first.is_new_user is True
    assert second.is_new_user is False
    assert first.user.id == second.user.id


@pytest.mark.asyncio
async def test_login_with_invalid_token_raises_unauthorized(auth_service):
    with pytest.raises(UnauthorizedError):
        await auth_service.login_with_firebase_id_token("bad-token", device_name=None, ip_address=None)


@pytest.mark.asyncio
async def test_refresh_rotates_token_and_old_one_becomes_invalid(auth_service):
    result = await auth_service.login_with_firebase_id_token("valid-token", device_name=None, ip_address=None)
    old_refresh = result.tokens.refresh_token

    new_tokens = await auth_service.refresh_access_token(old_refresh)
    assert new_tokens.refresh_token != old_refresh

    # The old refresh token was revoked as part of rotation — reusing it must fail.
    with pytest.raises(UnauthorizedError):
        await auth_service.refresh_access_token(old_refresh)


@pytest.mark.asyncio
async def test_logout_revokes_refresh_token(auth_service):
    result = await auth_service.login_with_firebase_id_token("valid-token", device_name=None, ip_address=None)
    await auth_service.logout(result.tokens.refresh_token)

    with pytest.raises(UnauthorizedError):
        await auth_service.refresh_access_token(result.tokens.refresh_token)


@pytest.mark.asyncio
async def test_generated_usernames_are_unique_on_collision(auth_service, identity):
    # First user takes the natural username derived from the email local-part.
    await auth_service.login_with_firebase_id_token("valid-token", device_name=None, ip_address=None)

    # A second identity whose email local-part collides must get a disambiguated username.
    from dataclasses import replace

    colliding_identity = replace(identity, uid="firebase-uid-456", email="jane.runner@other.com")
    service2 = AuthService(
        user_repository=auth_service._users,
        session_repository=auth_service._sessions,
        firebase_verifier=FakeFirebaseVerifier(colliding_identity),
    )
    result2 = await service2.login_with_firebase_id_token("valid-token", device_name=None, ip_address=None)

    first_user = await auth_service._users.get_by_firebase_uid("firebase-uid-123")
    assert result2.user.username != first_user.username
