from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..models.feedback import Feedback, FeedbackStatus
from ..models.market import Market
from ..models.product import Product
from ..models.stall import Stall, StallVerificationStatus
from ..models.user import User, UserRole
from ..schemas.admin import AdminOverviewResponse


def get_overview(db: Session) -> AdminOverviewResponse:
    return AdminOverviewResponse(
        total_users=db.query(User).count(),
        customers=db.query(User).filter(User.role == UserRole.CUSTOMER.value).count(),
        shopkeepers=db.query(User).filter(User.role == UserRole.SHOPKEEPER.value).count(),
        administrators=db.query(User).filter(User.role == UserRole.ADMINISTRATOR.value).count(),
        total_markets=db.query(Market).count(),
        total_stalls=db.query(Stall).count(),
        pending_stalls=db.query(Stall)
        .filter(Stall.verification_status == StallVerificationStatus.PENDING.value)
        .count(),
        verified_stalls=db.query(Stall)
        .filter(Stall.verification_status == StallVerificationStatus.VERIFIED.value)
        .count(),
        rejected_stalls=db.query(Stall)
        .filter(Stall.verification_status == StallVerificationStatus.REJECTED.value)
        .count(),
        total_products=db.query(Product).count(),
        open_reports=db.query(Feedback)
        .filter(Feedback.status == FeedbackStatus.OPEN.value)
        .count(),
    )


def list_users(
    db: Session,
    *,
    role: UserRole | None = None,
    is_active: bool | None = None,
    limit: int = 100,
    offset: int = 0,
) -> list[User]:
    stmt = db.query(User)
    if role is not None:
        stmt = stmt.filter(User.role == role.value)
    if is_active is not None:
        stmt = stmt.filter(User.is_active == is_active)
    return stmt.order_by(User.id.asc()).offset(offset).limit(limit).all()


def set_user_active_status(
    db: Session,
    user_id: int,
    *,
    is_active: bool,
    actor_id: int,
) -> User:
    if user_id == actor_id and not is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Administrators cannot deactivate their own account here",
        )
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found",
        )
    user.is_active = is_active
    db.commit()
    db.refresh(user)
    return user


def approve_shopkeeper_user(db: Session, user_id: int) -> User:
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found",
        )
    user.role = UserRole.SHOPKEEPER.value
    user.is_active = True
    db.commit()
    db.refresh(user)
    return user


def list_pending_stall_approvals(
    db: Session,
    *,
    limit: int = 100,
    offset: int = 0,
) -> list[Stall]:
    return (
        db.query(Stall)
        .filter(Stall.verification_status == StallVerificationStatus.PENDING.value)
        .order_by(Stall.id.asc())
        .offset(offset)
        .limit(limit)
        .all()
    )


def decide_stall_approval(
    db: Session,
    stall_id: int,
    *,
    decision: StallVerificationStatus,
    note: str | None = None,
) -> Stall:
    stall = db.query(Stall).filter(Stall.id == stall_id).first()
    if stall is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Stall not found",
        )
    stall.verification_status = decision.value
    stall.verification_note = note
    if decision == StallVerificationStatus.REJECTED:
        stall.is_active = False
    elif decision == StallVerificationStatus.VERIFIED:
        stall.is_active = True
    db.commit()
    db.refresh(stall)
    return stall


def delete_stall(db: Session, stall_id: int) -> None:
    stall = db.query(Stall).filter(Stall.id == stall_id).first()
    if stall is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Stall not found",
        )
    db.delete(stall)
    db.commit()
