"""Plain-Python DTOs returned by AuthService — deliberately not Pydantic,
so the application layer has zero web-framework dependency. The api/ layer
maps these to Pydantic response models."""

from dataclasses import dataclass

from app.domain.entities.user import User


@dataclass(slots=True)
class AuthTokens:
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


@dataclass(slots=True)
class AuthResult:
    user: User
    tokens: AuthTokens
    is_new_user: bool
