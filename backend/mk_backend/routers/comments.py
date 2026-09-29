from fastapi import APIRouter, Depends, Request
from sqlalchemy.orm import Session

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.like_notify import LikeNotifier
from mk_backend.models import User
from mk_backend.schemas.comment import CommentsOut
from mk_backend.schemas.like import LikeStateOut
from mk_backend.services.comments import comments_for_post, toggle_comment_like as toggle_comment_like_service

router = APIRouter(tags=["comments"])


def _notifier(request: Request) -> LikeNotifier:
    return request.app.state.like_notifier


@router.get("/posts/{post_id}/comments", response_model=CommentsOut)
def get_post_comments(
    post_id: str,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> CommentsOut:
    return comments_for_post(db, user.id, post_id)


@router.post("/comments/{comment_id}/like", response_model=LikeStateOut)
async def toggle_comment_like(
    comment_id: str,
    request: Request,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> LikeStateOut:
    return toggle_comment_like_service(db, _notifier(request), user, comment_id)
