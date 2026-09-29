from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from mk_backend.like_notify import SCOPE_POST_COMMENTS, LikeNotifier
from mk_backend.likes import TARGET_COMMENT, like_stats, toggle_like
from mk_backend.models import Comment, Post, User
from mk_backend.schemas.comment import CommentOut, CommentsOut
from mk_backend.schemas.like import LikeStateOut
from mk_backend.security import ApiError


def comments_for_post(db: Session, viewer_id: str, post_id: str) -> CommentsOut:
    post = db.scalar(select(Post).where(Post.id == post_id).options(selectinload(Post.comments).selectinload(Comment.author)))
    if post is None:
        raise ApiError("NOT_FOUND", "Post not found", 404)

    stats = like_stats(db, TARGET_COMMENT, [comment.id for comment in post.comments], viewer_id)
    return CommentsOut(
        comments=[
            CommentOut(
                id=comment.id,
                body=comment.body,
                post_id=comment.post_id,
                user_id=comment.user_id,
                username=comment.author.username,
                likes_count=stats[comment.id][0],
                liked_by_me=stats[comment.id][1],
            )
            for comment in post.comments
        ]
    )


def toggle_comment_like(db: Session, notifier: LikeNotifier, user: User, comment_id: str) -> LikeStateOut:
    comment = db.scalar(select(Comment).where(Comment.id == comment_id))
    if comment is None:
        raise ApiError("NOT_FOUND", "Comment not found", 404)
    state = toggle_like(
        db,
        user_id=user.id,
        owner_user_id=comment.user_id,
        target_type=TARGET_COMMENT,
        target_id=comment.id,
    )
    notifier.note(SCOPE_POST_COMMENTS, comment.post_id, TARGET_COMMENT, comment.id)
    return state
