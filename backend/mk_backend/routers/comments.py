from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.models import Comment, Post, User
from mk_backend.schemas.comment import CommentOut, CommentsOut
from mk_backend.security import ApiError

router = APIRouter(tags=["comments"])


@router.get("/posts/{post_id}/comments", response_model=CommentsOut)
def get_post_comments(
    post_id: str,
    _user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> CommentsOut:
    post = db.scalar(select(Post).where(Post.id == post_id).options(selectinload(Post.comments).selectinload(Comment.author)))
    if post is None:
        raise ApiError("NOT_FOUND", "Post not found", 404)

    return CommentsOut(
        comments=[
            CommentOut(
                id=c.id,
                body=c.body,
                post_id=c.post_id,
                user_id=c.user_id,
                username=c.author.username,
            )
            for c in post.comments
        ]
    )
