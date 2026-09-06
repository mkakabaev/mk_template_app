from pydantic import BaseModel, ConfigDict, Field


class CommentOut(BaseModel):
    model_config = ConfigDict(populate_by_name=True, ser_json_by_alias=True)

    id: int
    body: str
    post_id: int = Field(serialization_alias="postId")
    user_id: int = Field(serialization_alias="userId")
    username: str


class CommentsOut(BaseModel):
    comments: list[CommentOut]
