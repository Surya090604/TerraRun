from dataclasses import dataclass
from datetime import datetime
from uuid import UUID


@dataclass(slots=True)
class Session:
    """A single issued refresh token, tracked so it can be revoked
    independently of other devices ("secure logout")."""

    id: UUID
    user_id: UUID
    refresh_token_jti: str
    device_name: str | None
    ip_address: str | None
    expires_at: datetime
    revoked: bool
    last_seen_at: datetime
