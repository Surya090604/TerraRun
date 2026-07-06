import uuid
from datetime import datetime

from sqlalchemy import DateTime, Integer, String
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from app.infrastructure.database.base import Base, UUIDPrimaryKeyMixin


class LeaderboardSnapshotModel(Base, UUIDPrimaryKeyMixin):
    """Periodic materialized leaderboard rows, written by a scheduled job
    (Phase 3) rather than computed live on every request. `scope` +
    `scope_value` together identify the leaderboard (e.g. scope="city",
    scope_value="San Francisco"; scope="global", scope_value=None)."""

    __tablename__ = "leaderboard_snapshots"

    scope: Mapped[str] = mapped_column(String(16), nullable=False, index=True)  # global | country | state | city | friends
    scope_value: Mapped[str | None] = mapped_column(String(120), nullable=True, index=True)
    user_id: Mapped[uuid.UUID] = mapped_column(PGUUID(as_uuid=True), nullable=False, index=True)
    rank: Mapped[int] = mapped_column(Integer, nullable=False)
    score: Mapped[int] = mapped_column(Integer, nullable=False)  # XP, at this snapshot's scoring definition
    computed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, index=True)
