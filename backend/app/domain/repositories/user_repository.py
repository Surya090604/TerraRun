"""Abstract repository interface for User persistence.

`application/` depends on this abstraction, never on the concrete
SQLAlchemy implementation in `infrastructure/`. This is what makes the
auth service unit-testable with an in-memory fake (see tests/test_auth_service.py)
without a database.
"""

from abc import ABC, abstractmethod
from uuid import UUID

from app.domain.entities.user import User


class UserRepository(ABC):
    @abstractmethod
    async def get_by_id(self, user_id: UUID) -> User | None: ...

    @abstractmethod
    async def get_by_firebase_uid(self, firebase_uid: str) -> User | None: ...

    @abstractmethod
    async def get_by_username(self, username: str) -> User | None: ...

    @abstractmethod
    async def create(self, user: User) -> User: ...

    @abstractmethod
    async def update(self, user: User) -> User: ...
