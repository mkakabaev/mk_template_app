from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from mk_backend.database import get_db
from mk_backend.deps import get_current_user
from mk_backend.models import Post, User
from mk_backend.schemas.post import PostOut, PostsOut

router = APIRouter(tags=["posts"])


@router.get("/user/{user_id}/posts", response_model=PostsOut)
def get_posts_for_user(
    user_id: str,
    _user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    limit: int | None = Query(default=None),
) -> PostsOut:
    stmt = select(Post).where(Post.user_id == user_id).options(selectinload(Post.comments)).order_by(Post.id)
    if limit is not None:
        stmt = stmt.limit(limit)
    posts = db.scalars(stmt).all()
    return PostsOut(
        posts=[
            PostOut(
                id=p.id,
                title=p.title,
                body=p.body,
                user_id=p.user_id,
                tags=list(p.tags or []),
                comments_count=len(p.comments),
                created_at=p.created_at,
            )
            for p in posts
        ]
    )
