from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.models import User
from mk_backend.schemas.user import UserMeResponse, UsersResponse

router = APIRouter(tags=["users"])


def _to_response(user: User) -> UserMeResponse:
    return UserMeResponse(
        id=user.id,
        username=user.username,
        first_name=user.first_name,
        last_name=user.last_name,
        image=user.image,
    )


@router.get("/users", response_model=UsersResponse)
def list_users(_: User = Depends(get_current_user), db: Session = Depends(get_db)) -> UsersResponse:
    rows = db.scalars(select(User).order_by(User.username, User.id)).all()
    return UsersResponse(users=[_to_response(user) for user in rows])


@router.get("/user/me", response_model=UserMeResponse)
def get_me(user: User = Depends(get_current_user)) -> UserMeResponse:
    return _to_response(user)
