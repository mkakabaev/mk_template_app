from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class PostOut(BaseModel):
    model_config = ConfigDict(populate_by_name=True, ser_json_by_alias=True)

    id: str
    title: str
    body: str
    user_id: str = Field(serialization_alias="userId")
    tags: list[str]
    comments_count: int = Field(serialization_alias="commentsCount")
    likes_count: int = Field(serialization_alias="likesCount")
    liked_by_me: bool = Field(serialization_alias="likedByMe")
    created_at: datetime = Field(serialization_alias="createdAt")


class PostsOut(BaseModel):
    posts: list[PostOut]
