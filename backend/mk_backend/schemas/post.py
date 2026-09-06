from pydantic import BaseModel, ConfigDict, Field


class PostOut(BaseModel):
    model_config = ConfigDict(populate_by_name=True, ser_json_by_alias=True)

    id: int
    title: str
    body: str
    user_id: int = Field(serialization_alias="userId")
    tags: list[str]
    comments_count: int = Field(serialization_alias="commentsCount")


class PostsOut(BaseModel):
    posts: list[PostOut]
