from fastapi import APIRouter, Depends

from mk_backend.deps import get_current_user
from mk_backend.models import User
from mk_backend.schemas.user import UserMeResponse

router = APIRouter(tags=["users"])


@router.get("/user/me", response_model=UserMeResponse)
def get_me(user: User = Depends(get_current_user)) -> UserMeResponse:
    return UserMeResponse(
        id=user.id,
        username=user.username,
        first_name=user.first_name,
        last_name=user.last_name,
        image=user.image,
    )
