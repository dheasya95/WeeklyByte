from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field, field_validator


class ProductCreate(BaseModel):
    stall_id: int
    category_id: int | None = None
    name: str = Field(..., min_length=1, max_length=160)
    description: str | None = Field(default=None, max_length=500)
    price: Decimal = Field(..., gt=0, max_digits=10, decimal_places=2)
    unit: str = Field(default="item", min_length=1, max_length=32)
    is_available: bool = True

    @field_validator("name", "unit")
    @classmethod
    def strip_required(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Field cannot be blank")
        return cleaned


class ProductUpdate(BaseModel):
    model_config = ConfigDict(extra="ignore")

    category_id: int | None = None
    name: str | None = Field(default=None, min_length=1, max_length=160)
    description: str | None = Field(default=None, max_length=500)
    price: Decimal | None = Field(default=None, gt=0, max_digits=10, decimal_places=2)
    unit: str | None = Field(default=None, min_length=1, max_length=32)
    is_available: bool | None = None

    @field_validator("name", "unit")
    @classmethod
    def strip_optional(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Field cannot be blank")
        return cleaned


class ProductPriceUpdate(BaseModel):
    price: Decimal = Field(..., gt=0, max_digits=10, decimal_places=2)
    unit: str | None = Field(default=None, min_length=1, max_length=32)

    @field_validator("unit")
    @classmethod
    def strip_unit(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Unit cannot be blank")
        return cleaned


class ProductAvailabilityUpdate(BaseModel):
    is_available: bool


class ProductResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    stall_id: int
    category_id: int | None
    name: str
    description: str | None
    price: Decimal
    unit: str
    is_available: bool
    created_at: datetime
