from datetime import datetime

from pydantic import BaseModel, ConfigDict

from .stall import StallResponse


class FavoriteStallResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    stall_id: int
    created_at: datetime
    stall: StallResponse | None = None


class FavoriteStatusResponse(BaseModel):
    stall_id: int
    is_favorite: bool


class ClearResultResponse(BaseModel):
    deleted_count: int
