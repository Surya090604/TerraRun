from uuid import UUID

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.entities.user import AuthProvider, User
from app.domain.repositories.user_repository import UserRepository
from app.infrastructure.database.models.user import UserModel


def _to_entity(model: UserModel) -> User:
    return User(
        id=model.id,
        firebase_uid=model.firebase_uid,
        auth_provider=AuthProvider(model.auth_provider),
        email=model.email,
        username=model.username,
        display_name=model.display_name,
        avatar_url=model.avatar_url,
        level=model.level,
        xp=model.xp,
        total_distance_meters=model.total_distance_meters,
        total_runs=model.total_runs,
        territory_count=model.territory_count,
        current_streak_days=model.current_streak_days,
        longest_streak_days=model.longest_streak_days,
        last_run_at=model.last_run_at,
        created_at=model.created_at,
        updated_at=model.updated_at,
        is_active=model.is_active,
    )


class SQLAlchemyUserRepository(UserRepository):
    def __init__(self, session: AsyncSession) -> None:
        self._session = session

    async def get_by_id(self, user_id: UUID) -> User | None:
        model = await self._session.get(UserModel, user_id)
        return _to_entity(model) if model else None

    async def get_by_firebase_uid(self, firebase_uid: str) -> User | None:
        result = await self._session.execute(
            select(UserModel).where(UserModel.firebase_uid == firebase_uid)
        )
        model = result.scalar_one_or_none()
        return _to_entity(model) if model else None

    async def get_by_username(self, username: str) -> User | None:
        result = await self._session.execute(select(UserModel).where(UserModel.username == username))
        model = result.scalar_one_or_none()
        return _to_entity(model) if model else None

    async def create(self, user: User) -> User:
        model = UserModel(
            id=user.id,
            firebase_uid=user.firebase_uid,
            auth_provider=user.auth_provider.value,
            email=user.email,
            username=user.username,
            display_name=user.display_name,
            avatar_url=user.avatar_url,
            level=user.level,
            xp=user.xp,
            total_distance_meters=user.total_distance_meters,
            total_runs=user.total_runs,
            territory_count=user.territory_count,
            current_streak_days=user.current_streak_days,
            longest_streak_days=user.longest_streak_days,
            last_run_at=user.last_run_at,
            is_active=user.is_active,
        )
        self._session.add(model)
        await self._session.flush()
        await self._session.refresh(model)
        return _to_entity(model)

    async def update(self, user: User) -> User:
        model = await self._session.get(UserModel, user.id)
        if model is None:
            raise ValueError(f"User {user.id} not found")
        model.display_name = user.display_name
        model.avatar_url = user.avatar_url
        model.level = user.level
        model.xp = user.xp
        model.total_distance_meters = user.total_distance_meters
        model.total_runs = user.total_runs
        model.territory_count = user.territory_count
        model.current_streak_days = user.current_streak_days
        model.longest_streak_days = user.longest_streak_days
        model.last_run_at = user.last_run_at
        model.is_active = user.is_active
        await self._session.flush()
        await self._session.refresh(model)
        return _to_entity(model)
