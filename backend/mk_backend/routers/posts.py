from fastapi import APIRouter, Depends, Query, Request
from sqlalchemy.orm import Session

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.like_notify import LikeNotifier
from mk_backend.models import User
from mk_backend.schemas.like import LikeStateOut
from mk_backend.schemas.post import PostsOut
from mk_backend.services.posts import posts_for_user, toggle_post_like as toggle_post_like_service

router = APIRouter(tags=["posts"])


def _notifier(request: Request) -> LikeNotifier:
    return request.app.state.like_notifier


@router.get("/user/{user_id}/posts", response_model=PostsOut)
def get_posts_for_user(
    user_id: str,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    limit: int | None = Query(default=None),
) -> PostsOut:
    return posts_for_user(db, user.id, user_id, limit)


@router.post("/posts/{post_id}/like", response_model=LikeStateOut)
async def toggle_post_like(
    post_id: str,
    request: Request,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> LikeStateOut:
    return toggle_post_like_service(db, _notifier(request), user, post_id)
