from pydantic import BaseModel, ConfigDict, Field


class LikeStateOut(BaseModel):
    model_config = ConfigDict(populate_by_name=True, ser_json_by_alias=True)

    likes_count: int = Field(serialization_alias="likesCount")
    liked_by_me: bool = Field(serialization_alias="likedByMe")
