import uuid
from datetime import datetime

from geoalchemy2 import Geography
from sqlalchemy import DateTime, Float, ForeignKey, Integer, String
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from app.infrastructure.database.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class RunModel(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    __tablename__ = "runs"

    user_id: Mapped[uuid.UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    status: Mapped[str] = mapped_column(String(16), default="active", nullable=False)

    started_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    ended_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    # GEOGRAPHY(LINESTRING) so client route rendering + server distance
    # recomputation both work directly in meters/degrees without manual
    # projection. SRID 4326 = WGS84, the standard GPS coordinate system.
    route: Mapped[str | None] = mapped_column(Geography(geometry_type="LINESTRING", srid=4326), nullable=True)

    distance_meters: Mapped[float] = mapped_column(Float, default=0.0, nullable=False)
    duration_seconds: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    average_pace_seconds_per_km: Mapped[float | None] = mapped_column(Float, nullable=True)
    calories_estimate: Mapped[int | None] = mapped_column(Integer, nullable=True)
    elevation_gain_meters: Mapped[float | None] = mapped_column(Float, nullable=True)

    territories_captured: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    xp_earned: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    # Anti-spoofing metadata (Phase 2 will populate/consult these fully)
    max_reported_speed_mps: Mapped[float | None] = mapped_column(Float, nullable=True)
    flagged_suspicious: Mapped[bool] = mapped_column(default=False, nullable=False)
