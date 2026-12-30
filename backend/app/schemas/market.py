import re

from pydantic import BaseModel, ConfigDict, Field, field_validator

_TIME_PATTERN = re.compile(r"^([01]\d|2[0-3]):[0-5]\d$")


def _validate_hhmm(value: str | None) -> str | None:
    if value is None:
        return None
    cleaned = value.strip()
    if not cleaned:
        return None
    if not _TIME_PATTERN.match(cleaned):
        raise ValueError("Time must use 24-hour HH:MM format (e.g. 07:00 or 18:30).")
    return cleaned


class MarketCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=160)
    location: str = Field(..., min_length=1, max_length=255)
    address: str | None = Field(default=None, max_length=255)
    city: str | None = Field(default=None, max_length=120)
    state: str | None = Field(default=None, max_length=120)
    postal_code: str | None = Field(default=None, max_length=32)
    day_of_week: str = Field(..., min_length=3, max_length=32)
    operating_days: str | None = Field(default=None, max_length=160)
    opening_time: str | None = Field(default=None, max_length=16)
    closing_time: str | None = Field(default=None, max_length=16)
    stall_count: int = Field(default=0, ge=0)
    is_open: bool = True

    @field_validator("opening_time", "closing_time")
    @classmethod
    def check_time_format(cls, value: str | None) -> str | None:
        return _validate_hhmm(value)


class MarketUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=160)
    location: str | None = Field(default=None, min_length=1, max_length=255)
    address: str | None = Field(default=None, max_length=255)
    city: str | None = Field(default=None, max_length=120)
    state: str | None = Field(default=None, max_length=120)
    postal_code: str | None = Field(default=None, max_length=32)
    day_of_week: str | None = Field(default=None, min_length=3, max_length=32)
    operating_days: str | None = Field(default=None, max_length=160)
    opening_time: str | None = Field(default=None, max_length=16)
    closing_time: str | None = Field(default=None, max_length=16)
    stall_count: int | None = Field(default=None, ge=0)
    is_open: bool | None = None

    @field_validator("opening_time", "closing_time")
    @classmethod
    def check_time_format(cls, value: str | None) -> str | None:
        return _validate_hhmm(value)


class MarketAddressUpdate(BaseModel):
    location: str | None = Field(default=None, min_length=1, max_length=255)
    address: str | None = Field(default=None, max_length=255)
    city: str | None = Field(default=None, max_length=120)
    state: str | None = Field(default=None, max_length=120)
    postal_code: str | None = Field(default=None, max_length=32)


class MarketScheduleUpdate(BaseModel):
    day_of_week: str | None = Field(default=None, min_length=3, max_length=32)
    operating_days: str | None = Field(default=None, max_length=160)
    opening_time: str | None = Field(default=None, max_length=16)
    closing_time: str | None = Field(default=None, max_length=16)
    is_open: bool | None = None

    @field_validator("opening_time", "closing_time")
    @classmethod
    def check_time_format(cls, value: str | None) -> str | None:
        return _validate_hhmm(value)


class MarketAddressResponse(BaseModel):
    market_id: int
    name: str
    location: str
    address: str | None
    city: str | None
    state: str | None
    postal_code: str | None


class MarketScheduleResponse(BaseModel):
    market_id: int
    name: str
    day_of_week: str
    operating_days: str | None
    opening_time: str | None
    closing_time: str | None
    is_open: bool


class MarketResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    location: str
    address: str | None
    city: str | None
    state: str | None
    postal_code: str | None
    day_of_week: str
    operating_days: str | None
    opening_time: str | None
    closing_time: str | None
    stall_count: int
    is_open: bool
