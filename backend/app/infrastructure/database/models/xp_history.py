import uuid

from sqlalchemy import ForeignKey, Integer, String
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from app.infrastructure.database.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class XPHistoryModel(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    """Append-only XP ledger — the source of truth for a user's level.
    `users.xp` is a denormalized cache that must always equal the sum of
    this table's `amount` for that user; never write to `users.xp` without
    inserting a corresponding row here in the same transaction."""

    __tablename__ = "xp_history"

    user_id: Mapped[uuid.UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    amount: Mapped[int] = mapped_column(Integer, nullable=False)
    reason: Mapped[str] = mapped_column(String(32), nullable=False)  # distance | territory_capture | streak_bonus
    run_id: Mapped[uuid.UUID | None] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("runs.id", ondelete="SET NULL"), nullable=True
    )
