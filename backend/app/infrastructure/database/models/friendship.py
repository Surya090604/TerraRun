import uuid

from sqlalchemy import ForeignKey, String, UniqueConstraint
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from app.infrastructure.database.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class FriendshipModel(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    """Directed follow edge. Modeled as one-way follow (Strava/Instagram
    style) rather than mutual-friend-request, matching the spec's
    Search/Follow/Unfollow feature list — simpler state machine, no pending
    request status to manage for MVP."""

    __tablename__ = "friendships"
    __table_args__ = (UniqueConstraint("follower_id", "following_id", name="uq_friendship_pair"),)

    follower_id: Mapped[uuid.UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    following_id: Mapped[uuid.UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    status: Mapped[str] = mapped_column(String(16), default="active", nullable=False)
