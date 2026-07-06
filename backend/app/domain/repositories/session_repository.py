from abc import ABC, abstractmethod

from app.domain.entities.session import Session


class SessionRepository(ABC):
    @abstractmethod
    async def create(self, session: Session) -> Session: ...

    @abstractmethod
    async def get_by_jti(self, jti: str) -> Session | None: ...

    @abstractmethod
    async def revoke(self, jti: str) -> None: ...

    @abstractmethod
    async def revoke_all_for_user(self, user_id: str) -> None: ...

    @abstractmethod
    async def touch(self, jti: str) -> None:
        """Update last_seen_at — called on refresh-token use."""
        ...
