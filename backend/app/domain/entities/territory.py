"""The Territory domain entity — one H3 cell's ownership state.

Capture-percentage/ownership-transfer *logic* is a Phase 2 application
service (`TerritoryCaptureService`, not yet implemented — see ROADMAP.md).
This entity defines the shape of a cell's state that the map screen and
territory list already need to render against.
"""

from dataclasses import dataclass
from datetime import datetime
from uuid import UUID


@dataclass(slots=True)
class Territory:
    h3_index: str
    owner_id: UUID | None
    capture_percentage: float  # 0.0-100.0, contested cells sit between
    level: int
    last_captured_at: datetime | None
    created_at: datetime
