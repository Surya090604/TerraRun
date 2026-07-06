"""FastAPI dependency wiring — the only place that constructs
application-layer services from infrastructure implementations. Routers
depend on these, never on concrete infrastructure classes directly.
"""

import uuid
from typing import Annotated

from fastapi import Depends, Header
from sqlalchemy.ext.asyncio import AsyncSession

from app.application.auth.auth_service import AuthService
from app.core.exceptions import UnauthorizedError
from app.core.security import TokenType, decode_token
from app.domain.entities.user import User
from app.infrastructure.auth.firebase import FirebaseAuthVerifier
from app.infrastructure.database.session import get_db_session
from app.infrastructure.repositories.session_repository_impl import SQLAlchemySessionRepository
from app.infrastructure.repositories.user_repository_impl import SQLAlchemyUserRepository

DbSession = Annotated[AsyncSession, Depends(get_db_session)]


def get_auth_service(db: DbSession) -> AuthService:
    return AuthService(
        user_repository=SQLAlchemyUserRepository(db),
        session_repository=SQLAlchemySessionRepository(db),
        firebase_verifier=FirebaseAuthVerifier(),
    )


AuthServiceDep = Annotated[AuthService, Depends(get_auth_service)]


async def get_current_user(
    db: DbSession,
    authorization: Annotated[str | None, Header()] = None,
) -> User:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise UnauthorizedError("Missing or malformed Authorization header.", error_code="missing_token")

    token = authorization.split(" ", 1)[1]
    try:
        payload = decode_token(token, TokenType.ACCESS)
    except Exception as exc:
        raise UnauthorizedError("Invalid or expired access token.", error_code="invalid_access_token") from exc

    repo = SQLAlchemyUserRepository(db)
    user = await repo.get_by_id(uuid.UUID(payload.sub))
    if user is None or not user.is_active:
        raise UnauthorizedError("User not found or inactive.", error_code="user_inactive")
    return user


CurrentUser = Annotated[User, Depends(get_current_user)]
