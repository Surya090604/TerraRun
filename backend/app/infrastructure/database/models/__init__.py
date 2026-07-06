"""Import every model module here so Alembic's autogenerate (which inspects
`Base.metadata`) sees the full schema regardless of which module triggered
the import."""

from app.infrastructure.database.models.device_token import DeviceTokenModel
from app.infrastructure.database.models.friendship import FriendshipModel
from app.infrastructure.database.models.leaderboard import LeaderboardSnapshotModel
from app.infrastructure.database.models.notification import NotificationModel
from app.infrastructure.database.models.run import RunModel
from app.infrastructure.database.models.session import SessionModel
from app.infrastructure.database.models.territory import TerritoryHistoryModel, TerritoryModel
from app.infrastructure.database.models.user import UserModel
from app.infrastructure.database.models.xp_history import XPHistoryModel

__all__ = [
    "UserModel",
    "RunModel",
    "TerritoryModel",
    "TerritoryHistoryModel",
    "FriendshipModel",
    "NotificationModel",
    "XPHistoryModel",
    "LeaderboardSnapshotModel",
    "DeviceTokenModel",
    "SessionModel",
]
