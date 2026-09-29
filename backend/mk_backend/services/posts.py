from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from mk_backend.like_notify import SCOPE_USER_POSTS, LikeNotifier
from mk_backend.likes import TARGET_POST, like_stats, toggle_like
from mk_backend.models import Post, User
from mk_backend.schemas.like import LikeStateOut
from mk_backend.schemas.post import PostOut, PostsOut
from mk_backend.security import ApiError


def posts_for_user(db: Session, viewer_id: str, user_id: str, limit: int | None) -> PostsOut:
    stmt = select(Post).where(Post.user_id == user_id).options(selectinload(Post.comments)).order_by(Post.id)
    if limit is not None:
        stmt = stmt.limit(limit)
    posts = db.scalars(stmt).all()
    stats = like_stats(db, TARGET_POST, [post.id for post in posts], viewer_id)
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


def toggle_post_like(db: Session, notifier: LikeNotifier, user: User, post_id: str) -> LikeStateOut:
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
    notifier.note(SCOPE_USER_POSTS, post.user_id, TARGET_POST, post.id)
    return state
