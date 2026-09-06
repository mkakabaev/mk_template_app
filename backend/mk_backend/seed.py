from sqlalchemy import func, select
from sqlalchemy.orm import Session

from mk_backend.config import Settings
from mk_backend.content import make_seed_user, provision_user_content
from mk_backend.models import User


def seed_if_empty(db: Session, settings: Settings) -> None:
    count = db.scalar(select(func.count()).select_from(User)) or 0
    if count > 0:
        return

    users = []
    for _ in range(settings.seed_user_count):
        user = make_seed_user(db)
        db.flush()
        users.append(user)
    for user in users:
        provision_user_content(db, user)
