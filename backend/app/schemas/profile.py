import re
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, field_validator

from ..models.user import UserRole

_PHONE_PATTERN = re.compile(r"^\+?[0-9\s\-()]{7,20}$")


class ProfileResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    email: str
    role: UserRole
    phone_number: str | None
    bio: str | None
    avatar_url: str | None
    is_active: bool
    created_at: datetime
    updated_at: datetime


class AccountInfoResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    email: str
    role: UserRole
    phone_number: str | None
    is_active: bool
    created_at: datetime
    updated_at: datetime


class ProfileUpdateRequest(BaseModel):
    model_config = ConfigDict(extra="ignore")

    name: str | None = Field(default=None, min_length=1, max_length=120)
    bio: str | None = Field(default=None, max_length=500)
    avatar_url: str | None = Field(default=None, max_length=500)

    @field_validator("avatar_url")
    @classmethod
    def validate_avatar_url(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        if not cleaned:
            return None
        if not cleaned.startswith(("https://", "http://")):
            raise ValueError("avatar_url must start with http:// or https://")
        return cleaned


class PhoneUpdateRequest(BaseModel):
    phone_number: str = Field(..., min_length=7, max_length=20)

    @field_validator("phone_number")
    @classmethod
    def validate_phone_number(cls, value: str) -> str:
        cleaned = value.strip()
        if not _PHONE_PATTERN.match(cleaned):
            raise ValueError(
                "Invalid phone number format. Use 7-20 digits with optional +, spaces, dashes, or parentheses."
            )
        return cleaned


class PasswordChangeRequest(BaseModel):
    current_password: str = Field(..., min_length=1, max_length=128)
    new_password: str = Field(..., min_length=8, max_length=128)


class MessageResponse(BaseModel):
    message: str
