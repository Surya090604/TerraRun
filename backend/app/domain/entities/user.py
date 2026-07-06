"""The User domain entity — pure Python, no ORM/framework dependency.

This is what `application/` services operate on. `infrastructure/database`
maps between this and the SQLAlchemy `UserModel`.
"""

from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum
from uuid import UUID


class AuthProvider(StrEnum):
    GOOGLE = "google"
    APPLE = "apple"


@dataclass(slots=True)
class User:
    id: UUID
    firebase_uid: str
    auth_provider: AuthProvider
    email: str
    username: str
    display_name: str
    avatar_url: str | None
    level: int
    xp: int
    total_distance_meters: float
    total_runs: int
    territory_count: int
    current_streak_days: int
    longest_streak_days: int
    last_run_at: datetime | None
    created_at: datetime
    updated_at: datetime
    is_active: bool = True

    @staticmethod
    def new(
        *,
        id: UUID,
        firebase_uid: str,
        auth_provider: AuthProvider,
        email: str,
        username: str,
        display_name: str,
        avatar_url: str | None = None,
    ) -> "User":
        """Factory for a brand-new user at first login — all progression
        stats start at zero, keeping "what counts as a new user" in one
        place instead of scattered default values."""
        now = datetime.utcnow()
        return User(
            id=id,
            firebase_uid=firebase_uid,
            auth_provider=auth_provider,
            email=email,
            username=username,
            display_name=display_name,
            avatar_url=avatar_url,
            level=1,
            xp=0,
            total_distance_meters=0.0,
            total_runs=0,
            territory_count=0,
            current_streak_days=0,
            longest_streak_days=0,
            last_run_at=None,
            created_at=now,
            updated_at=now,
            is_active=True,
        )
