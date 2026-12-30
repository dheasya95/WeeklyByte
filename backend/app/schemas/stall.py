from pydantic import BaseModel, ConfigDict, Field, field_validator

from ..models.stall import StallVerificationStatus


class CategoryResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    slug: str
    description: str | None


class StallCreate(BaseModel):
    market_id: int
    name: str = Field(..., min_length=1, max_length=160)
    category: str = Field(..., min_length=1, max_length=80)
    category_id: int | None = None
    number: str = Field(..., min_length=1, max_length=32)
    description: str | None = Field(default=None, max_length=500)

    @field_validator("name", "category", "number")
    @classmethod
    def strip_required(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Field cannot be blank")
        return cleaned


class StallUpdate(BaseModel):
    model_config = ConfigDict(extra="ignore")

    name: str | None = Field(default=None, min_length=1, max_length=160)
    category: str | None = Field(default=None, min_length=1, max_length=80)
    category_id: int | None = None
    number: str | None = Field(default=None, min_length=1, max_length=32)
    description: str | None = Field(default=None, max_length=500)
    is_active: bool | None = None

    @field_validator("name", "category", "number")
    @classmethod
    def strip_optional(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Field cannot be blank")
        return cleaned


class StallVerificationUpdate(BaseModel):
    verification_status: StallVerificationStatus
    verification_note: str | None = Field(default=None, max_length=500)


class StallResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    market_id: int
    category_id: int | None
    owner_id: int | None
    name: str
    category: str
    number: str
    description: str | None
    is_active: bool
    verification_status: StallVerificationStatus
    verification_note: str | None
