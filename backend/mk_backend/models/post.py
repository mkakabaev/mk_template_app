from typing import TYPE_CHECKING
from uuid import uuid4

from sqlalchemy import ForeignKey, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from mk_backend.models.base import Base

if TYPE_CHECKING:
    from mk_backend.models.comment import Comment
    from mk_backend.models.user import User


class Post(Base):
    __tablename__ = "post"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid4()))
    title: Mapped[str] = mapped_column(Text)
    body: Mapped[str] = mapped_column(Text)
    user_id: Mapped[str] = mapped_column(String(36), ForeignKey("user.id"), index=True)
    tags: Mapped[list[str]] = mapped_column(JSON, default=list)

    author: Mapped["User"] = relationship(back_populates="posts")
    comments: Mapped[list["Comment"]] = relationship(back_populates="post", cascade="all, delete-orphan")
