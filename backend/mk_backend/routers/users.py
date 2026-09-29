from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.models import User
from mk_backend.schemas.user import UserMeResponse, UsersResponse
from mk_backend.services.users import list_users, to_user

router = APIRouter(tags=["users"])


@router.get("/users", response_model=UsersResponse)
def get_users(_: User = Depends(get_current_user), db: Session = Depends(get_db)) -> UsersResponse:
    return list_users(db)


@router.get("/user/me", response_model=UserMeResponse)
def get_me(user: User = Depends(get_current_user)) -> UserMeResponse:
    return to_user(user)
