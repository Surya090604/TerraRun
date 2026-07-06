from datetime import datetime, timezone
from uuid import UUID

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.entities.session import Session
from app.domain.repositories.session_repository import SessionRepository
from app.infrastructure.database.models.session import SessionModel


def _to_entity(model: SessionModel) -> Session:
    return Session(
        id=model.id,
        user_id=model.user_id,
        refresh_token_jti=model.refresh_token_jti,
        device_name=model.device_name,
        ip_address=model.ip_address,
        expires_at=model.expires_at,
        revoked=model.revoked,
        last_seen_at=model.last_seen_at,
    )


class SQLAlchemySessionRepository(SessionRepository):
    def __init__(self, session: AsyncSession) -> None:
        self._session = session

    async def create(self, session: Session) -> Session:
        model = SessionModel(
            id=session.id,
            user_id=session.user_id,
            refresh_token_jti=session.refresh_token_jti,
            device_name=session.device_name,
            ip_address=session.ip_address,
            expires_at=session.expires_at,
            revoked=session.revoked,
            last_seen_at=session.last_seen_at,
        )
        self._session.add(model)
        await self._session.flush()
        await self._session.refresh(model)
        return _to_entity(model)

    async def get_by_jti(self, jti: str) -> Session | None:
        result = await self._session.execute(
            select(SessionModel).where(SessionModel.refresh_token_jti == jti)
        )
        model = result.scalar_one_or_none()
        return _to_entity(model) if model else None

    async def revoke(self, jti: str) -> None:
        await self._session.execute(
            update(SessionModel).where(SessionModel.refresh_token_jti == jti).values(revoked=True)
        )
        await self._session.flush()

    async def revoke_all_for_user(self, user_id: str) -> None:
        await self._session.execute(
            update(SessionModel).where(SessionModel.user_id == UUID(str(user_id))).values(revoked=True)
        )
        await self._session.flush()

    async def touch(self, jti: str) -> None:
        await self._session.execute(
            update(SessionModel)
            .where(SessionModel.refresh_token_jti == jti)
            .values(last_seen_at=datetime.now(timezone.utc))
        )
        await self._session.flush()
