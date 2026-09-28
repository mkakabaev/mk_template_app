from fastapi import APIRouter, Depends, Query, Request
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.like_notify import SCOPE_USER_POSTS, LikeNotifier
from mk_backend.likes import TARGET_POST, like_stats, toggle_like
from mk_backend.models import Post, User
from mk_backend.schemas.like import LikeStateOut
from mk_backend.schemas.post import PostOut, PostsOut
from mk_backend.security import ApiError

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
    stmt = select(Post).where(Post.user_id == user_id).options(selectinload(Post.comments)).order_by(Post.id)
    if limit is not None:
        stmt = stmt.limit(limit)
    posts = db.scalars(stmt).all()
    stats = like_stats(db, TARGET_POST, [post.id for post in posts], user.id)
    return PostsOut(
        posts=[
            PostOut(
                id=post.id,
                title=post.title,
                body=post.body,
                user_id=post.user_id,
                tags=list(post.tags or []),
                comments_count=len(post.comments),
                likes_count=stats[post.id][0],
                liked_by_me=stats[post.id][1],
                created_at=post.created_at,
            )
            for post in posts
        ]
    )


@router.post("/posts/{post_id}/like", response_model=LikeStateOut)
async def toggle_post_like(
    post_id: str,
    request: Request,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> LikeStateOut:
    post = db.scalar(select(Post).where(Post.id == post_id))
    if post is None:
        raise ApiError("NOT_FOUND", "Post not found", 404)
    state = toggle_like(
        db,
        user_id=user.id,
        owner_user_id=post.user_id,
        target_type=TARGET_POST,
        target_id=post.id,
    )
    _notifier(request).note(SCOPE_USER_POSTS, post.user_id, TARGET_POST, post.id)
    return state
