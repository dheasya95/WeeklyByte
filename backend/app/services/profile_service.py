from datetime import UTC, datetime

from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..core.security import hash_password, verify_password
from ..models.user import User
from ..schemas.profile import PasswordChangeRequest, ProfileUpdateRequest


def update_profile(db: Session, user: User, payload: ProfileUpdateRequest) -> User:
    updates = payload.model_dump(exclude_unset=True)
    if "name" in updates and updates["name"] is not None:
        user.name = updates["name"].strip()
    if "bio" in updates:
        user.bio = updates["bio"].strip() if isinstance(updates["bio"], str) else None
    if "avatar_url" in updates:
        user.avatar_url = updates["avatar_url"]
    user.updated_at = datetime.now(UTC)
    db.commit()
    db.refresh(user)
    return user


def update_phone_number(db: Session, user: User, phone_number: str) -> User:
    existing = (
        db.query(User)
        .filter(User.phone_number == phone_number, User.id != user.id)
        .first()
    )
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Phone number is already associated with another account",
        )
    user.phone_number = phone_number
    user.updated_at = datetime.now(UTC)
    db.commit()
    db.refresh(user)
    return user


def remove_phone_number(db: Session, user: User) -> User:
    user.phone_number = None
    user.updated_at = datetime.now(UTC)
    db.commit()
    db.refresh(user)
    return user


def change_password(
    db: Session,
    user: User,
    payload: PasswordChangeRequest,
) -> None:
    if not verify_password(payload.current_password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Current password is incorrect",
        )
    if payload.current_password == payload.new_password:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="New password must be different from current password",
        )
    user.hashed_password = hash_password(payload.new_password)
    user.updated_at = datetime.now(UTC)
    db.commit()


def deactivate_account(db: Session, user: User) -> None:
    user.is_active = False
    user.updated_at = datetime.now(UTC)
    db.commit()
