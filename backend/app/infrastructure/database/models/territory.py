import uuid
from datetime import datetime

from geoalchemy2 import Geography
from sqlalchemy import DateTime, Float, ForeignKey, Integer, String
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from app.infrastructure.database.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class TerritoryModel(Base, TimestampMixin):
    """One row per H3 cell that has ever been contested. `h3_index` (the H3
    cell address, a fixed-length hex string) is the natural primary key —
    there is exactly one territory row per cell, never duplicated."""

    __tablename__ = "territories"

    h3_index: Mapped[str] = mapped_column(String(16), primary_key=True)
    owner_id: Mapped[uuid.UUID | None] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("users.id", ondelete="SET NULL"), index=True, nullable=True
    )
    capture_percentage: Mapped[float] = mapped_column(Float, default=0.0, nullable=False)
    level: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    last_captured_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    # Cell boundary polygon, precomputed from h3.cell_to_boundary at write
    # time — lets the map screen render territory fills with a single
    # bounding-box spatial query instead of recomputing H3 geometry per
    # request.
    boundary: Mapped[str | None] = mapped_column(Geography(geometry_type="POLYGON", srid=4326), nullable=True)


class TerritoryHistoryModel(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    """Append-only ownership-change ledger — required by the spec's "History"
    field on each cell, and doubles as the audit trail for anti-abuse
    review."""

    __tablename__ = "territory_history"

    h3_index: Mapped[str] = mapped_column(String(16), ForeignKey("territories.h3_index"), index=True, nullable=False)
    previous_owner_id: Mapped[uuid.UUID | None] = mapped_column(PGUUID(as_uuid=True), nullable=True)
    new_owner_id: Mapped[uuid.UUID] = mapped_column(PGUUID(as_uuid=True), nullable=False)
    run_id: Mapped[uuid.UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("runs.id", ondelete="CASCADE"), nullable=False
    )
    captured_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
