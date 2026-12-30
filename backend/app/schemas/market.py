from pydantic import BaseModel, ConfigDict, Field


class MarketCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=160)
    location: str = Field(..., min_length=1, max_length=255)
    day_of_week: str = Field(..., min_length=3, max_length=32)
    stall_count: int = Field(default=0, ge=0)
    is_open: bool = True


class MarketUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=160)
    location: str | None = Field(default=None, min_length=1, max_length=255)
    day_of_week: str | None = Field(default=None, min_length=3, max_length=32)
    stall_count: int | None = Field(default=None, ge=0)
    is_open: bool | None = None


class MarketResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    location: str
    day_of_week: str
    stall_count: int
    is_open: bool
