from pydantic import BaseModel, ConfigDict, Field


class CommentOut(BaseModel):
    model_config = ConfigDict(populate_by_name=True, ser_json_by_alias=True)

    id: str
    body: str
    post_id: str = Field(serialization_alias="postId")
    user_id: str = Field(serialization_alias="userId")
    username: str
    likes_count: int = Field(serialization_alias="likesCount")
    liked_by_me: bool = Field(serialization_alias="likedByMe")


class CommentsOut(BaseModel):
    comments: list[CommentOut]
