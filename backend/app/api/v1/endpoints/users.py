from fastapi import APIRouter

from app.api.deps import CurrentUser
from app.api.v1.schemas.auth import UserProfileResponse

router = APIRouter(prefix="/users", tags=["users"])


@router.get("/me", response_model=UserProfileResponse)
async def get_current_user_profile(current_user: CurrentUser) -> UserProfileResponse:
    """The authenticated user's own profile — backs the Home screen header
    and the Profile screen. Full CRUD (username change, avatar upload,
    other users' public profiles) is the next milestone; see ROADMAP.md."""
    return UserProfileResponse.model_validate(current_user)
