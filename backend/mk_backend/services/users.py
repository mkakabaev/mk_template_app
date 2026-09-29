from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.models import User
from mk_backend.schemas.user import UserMeResponse, UsersResponse


def to_user(user: User) -> UserMeResponse:
    return UserMeResponse(
        id=user.id,
        username=user.username,
        first_name=user.first_name,
        last_name=user.last_name,
        image=user.image,
    )


def list_users(db: Session) -> UsersResponse:
    rows = db.scalars(select(User).order_by(User.username, User.id)).all()
    return UsersResponse(users=[to_user(user) for user in rows])
