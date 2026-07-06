"""The Run domain entity.

Full GPS-point-level tracking logic lands in Phase 2. This entity captures
the shape needed now so the database schema and API contracts are stable
from day one — adding fields later is cheap, changing the schema after
Phase 2 ships is not.
"""

from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum
from uuid import UUID


class RunStatus(StrEnum):
    ACTIVE = "active"
    PAUSED = "paused"
    COMPLETED = "completed"
    DISCARDED = "discarded"


@dataclass(slots=True)
class RunSummary:
    """Aggregate stats for a completed run — what the Finish Run screen and
    history list need. The full route (list of GPS points) lives in
    infrastructure as a PostGIS LINESTRING and is not loaded into this
    lightweight entity for list views."""

    id: UUID
    user_id: UUID
    status: RunStatus
    started_at: datetime
    ended_at: datetime | None
    distance_meters: float
    duration_seconds: int
    average_pace_seconds_per_km: float | None
    calories_estimate: int | None
    elevation_gain_meters: float | None
    territories_captured: int
    xp_earned: int
