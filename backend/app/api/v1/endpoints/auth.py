from fastapi import APIRouter, Request, status

from app.api.deps import AuthServiceDep, CurrentUser
from app.api.v1.schemas.auth import (
    FirebaseLoginRequest,
    LoginResponse,
    LogoutRequest,
    RefreshRequest,
    TokenResponse,
    UserProfileResponse,
)
from app.core.rate_limit import limiter

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/login", response_model=LoginResponse, status_code=status.HTTP_200_OK)
@limiter.limit("10/minute")
async def login(request: Request, body: FirebaseLoginRequest, auth_service: AuthServiceDep) -> LoginResponse:
    """Exchange a Firebase ID token (from the client's Google/Apple sign-in)
    for a TerraRun access/refresh token pair. Creates the user on first
    login."""
    result = await auth_service.login_with_firebase_id_token(
        body.id_token,
        device_name=body.device_name,
        ip_address=request.client.host if request.client else None,
    )
    return LoginResponse(
        user=UserProfileResponse.model_validate(result.user),
        tokens=TokenResponse(
            access_token=result.tokens.access_token,
            refresh_token=result.tokens.refresh_token,
        ),
        is_new_user=result.is_new_user,
    )


@router.post("/refresh", response_model=TokenResponse)
@limiter.limit("30/minute")
async def refresh(request: Request, body: RefreshRequest, auth_service: AuthServiceDep) -> TokenResponse:
    """Rotate a refresh token for a new access/refresh pair. The old refresh
    token is revoked immediately (single use)."""
    tokens = await auth_service.refresh_access_token(body.refresh_token)
    return TokenResponse(access_token=tokens.access_token, refresh_token=tokens.refresh_token)


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(body: LogoutRequest, auth_service: AuthServiceDep, _current_user: CurrentUser) -> None:
    """Revoke a single device's refresh token."""
    await auth_service.logout(body.refresh_token)


@router.post("/logout-all", status_code=status.HTTP_204_NO_CONTENT)
async def logout_all(auth_service: AuthServiceDep, current_user: CurrentUser) -> None:
    """Revoke every session for the current user (e.g. "log out everywhere")."""
    await auth_service.logout_all_devices(current_user.id)
