from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, model_validator

from .market import MarketResponse
from .stall import StallResponse

HistoryItemType = Literal["stall", "market"]


class HistoryRecordCreate(BaseModel):
    stall_id: int | None = None
    market_id: int | None = None

    @model_validator(mode="after")
    def validate_single_target(self) -> "HistoryRecordCreate":
        if (self.stall_id is None) == (self.market_id is None):
            raise ValueError("Provide exactly one of 'stall_id' or 'market_id'")
        return self


class HistoryRecordResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    market_id: int | None
    stall_id: int | None
    view_count: int
    viewed_at: datetime
    market: MarketResponse | None = None
    stall: StallResponse | None = None
