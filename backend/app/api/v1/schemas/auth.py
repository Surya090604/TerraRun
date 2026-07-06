from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, Field


class FirebaseLoginRequest(BaseModel):
    id_token: str = Field(..., description="Firebase ID token obtained from the client-side Google/Apple sign-in flow.")
    device_name: str | None = Field(None, max_length=120, description="Human-readable device name, e.g. 'Surya's iPhone 15'.")


class RefreshRequest(BaseModel):
    refresh_token: str


class LogoutRequest(BaseModel):
    refresh_token: str


class UserProfileResponse(BaseModel):
    id: UUID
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

    model_config = {"from_attributes": True}


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class LoginResponse(BaseModel):
    user: UserProfileResponse
    tokens: TokenResponse
    is_new_user: bool
