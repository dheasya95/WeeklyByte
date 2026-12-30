from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import get_current_user
from ..models.user import User
from ..schemas.profile import (
    AccountInfoResponse,
    MessageResponse,
    PasswordChangeRequest,
    PhoneUpdateRequest,
    ProfileResponse,
    ProfileUpdateRequest,
)
from ..services import profile_service

router = APIRouter(prefix="/profile", tags=["profile"])


@router.get("", response_model=ProfileResponse)
def get_profile(current_user: User = Depends(get_current_user)) -> ProfileResponse:
    return ProfileResponse.model_validate(current_user)


@router.patch("", response_model=ProfileResponse)
def update_profile(
    payload: ProfileUpdateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ProfileResponse:
    user = profile_service.update_profile(db, current_user, payload)
    return ProfileResponse.model_validate(user)


@router.get("/account", response_model=AccountInfoResponse)
def get_account_info(
    current_user: User = Depends(get_current_user),
) -> AccountInfoResponse:
    return AccountInfoResponse.model_validate(current_user)


@router.put("/phone", response_model=ProfileResponse)
def set_phone_number(
    payload: PhoneUpdateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ProfileResponse:
    user = profile_service.update_phone_number(db, current_user, payload.phone_number)
    return ProfileResponse.model_validate(user)


@router.delete("/phone", response_model=ProfileResponse)
def delete_phone_number(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ProfileResponse:
    user = profile_service.remove_phone_number(db, current_user)
    return ProfileResponse.model_validate(user)


@router.post("/password", response_model=MessageResponse)
def change_password(
    payload: PasswordChangeRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> MessageResponse:
    profile_service.change_password(db, current_user, payload)
    return MessageResponse(message="Password updated successfully")


@router.delete("/account", response_model=MessageResponse)
def deactivate_account(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> MessageResponse:
    profile_service.deactivate_account(db, current_user)
    return MessageResponse(message="Account deactivated")
