import uuid

from sqlalchemy import Boolean, ForeignKey, String
from sqlalchemy.dialects.postgresql import JSONB, UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from app.infrastructure.database.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class NotificationModel(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    """Polymorphic notification row. `type` selects the client-side rendering
    template; `payload` carries type-specific data (e.g. {"h3_index": ...,
    "thief_username": ...} for a territory_stolen notification) so we don't
    need a new table per notification type."""

    __tablename__ = "notifications"

    user_id: Mapped[uuid.UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    type: Mapped[str] = mapped_column(String(32), nullable=False)  # territory_stolen | level_up | streak_reminder | friend_started_run
    payload: Mapped[dict] = mapped_column(JSONB, default=dict, nullable=False)
    is_read: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
