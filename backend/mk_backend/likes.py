from sqlalchemy import func, select
from sqlalchemy.orm import Session

from mk_backend.models import ContentLike
from mk_backend.schemas.like import LikeStateOut
from mk_backend.security import ApiError

TARGET_POST = "post"
TARGET_COMMENT = "comment"


def like_stats(
    db: Session,
    target_type: str,
    target_ids: list[str],
    user_id: str,
) -> dict[str, tuple[int, bool]]:
    if not target_ids:
        return {}

    counts = dict(
        db.execute(
            select(ContentLike.target_id, func.count())
            .where(ContentLike.target_type == target_type, ContentLike.target_id.in_(target_ids))
            .group_by(ContentLike.target_id)
        ).all()
    )
    mine = set(
        db.scalars(
            select(ContentLike.target_id).where(
                ContentLike.target_type == target_type,
                ContentLike.target_id.in_(target_ids),
                ContentLike.user_id == user_id,
            )
        ).all()
    )
    return {target_id: (int(counts.get(target_id, 0)), target_id in mine) for target_id in target_ids}


def toggle_like(
    db: Session,
    *,
    user_id: str,
    owner_user_id: str,
    target_type: str,
    target_id: str,
) -> LikeStateOut:
    if user_id == owner_user_id:
        raise ApiError("OWN_CONTENT", "Cannot like your own content", 403)

    existing = db.scalar(
        select(ContentLike).where(
            ContentLike.user_id == user_id,
            ContentLike.target_type == target_type,
            ContentLike.target_id == target_id,
        )
    )
    if existing is None:
        db.add(ContentLike(user_id=user_id, target_type=target_type, target_id=target_id))
        liked = True
    else:
        db.delete(existing)
        liked = False
    db.commit()

    count = db.scalar(
        select(func.count())
        .select_from(ContentLike)
        .where(ContentLike.target_type == target_type, ContentLike.target_id == target_id)
    )
    return LikeStateOut(likes_count=int(count or 0), liked_by_me=liked)
