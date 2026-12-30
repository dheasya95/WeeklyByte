from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, model_validator

from ..models.feedback import FeedbackStatus, FeedbackType


class FeedbackCreate(BaseModel):
    market_id: int | None = None
    stall_id: int | None = None
    rating: int = Field(..., ge=1, le=5)
    comment: str | None = Field(default=None, max_length=1000)

    @model_validator(mode="after")
    def require_target(self) -> "FeedbackCreate":
        if self.market_id is None and self.stall_id is None:
            raise ValueError("Provide at least one of 'market_id' or 'stall_id'")
        return self


class IncorrectStallReportCreate(BaseModel):
    stall_id: int
    reported_stall_number: str | None = Field(default=None, max_length=32)
    comment: str = Field(..., min_length=5, max_length=1000)


class MissingShopReportCreate(BaseModel):
    market_id: int
    reported_shop_name: str = Field(..., min_length=1, max_length=160)
    reported_stall_number: str | None = Field(default=None, max_length=32)
    comment: str | None = Field(default=None, max_length=1000)


class FeedbackStatusUpdate(BaseModel):
    status: FeedbackStatus
    resolution_note: str | None = Field(default=None, max_length=500)


class FeedbackResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    market_id: int | None
    stall_id: int | None
    feedback_type: FeedbackType
    status: FeedbackStatus
    rating: int | None
    comment: str | None
    reported_shop_name: str | None
    reported_stall_number: str | None
    resolution_note: str | None
    created_at: datetime
