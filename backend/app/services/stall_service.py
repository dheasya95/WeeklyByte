from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session

from ..models.category import Category
from ..models.market import Market
from ..models.stall import Stall, StallVerificationStatus
from ..models.user import User, UserRole
from ..schemas.stall import StallCreate, StallUpdate, StallVerificationUpdate


def list_categories(db: Session) -> list[Category]:
    return db.query(Category).order_by(Category.name.asc()).all()


def list_stalls(
    db: Session,
    *,
    market_id: int | None = None,
    query: str | None = None,
    category: str | None = None,
    category_id: int | None = None,
    number: str | None = None,
    verification_status: StallVerificationStatus | None = None,
    is_active: bool | None = None,
    limit: int = 50,
    offset: int = 0,
) -> list[Stall]:
    stmt = db.query(Stall)
    if market_id is not None:
        stmt = stmt.filter(Stall.market_id == market_id)
    if category_id is not None:
        stmt = stmt.filter(Stall.category_id == category_id)
    if category:
        stmt = stmt.filter(Stall.category.ilike(f"%{category.strip()}%"))
    if number:
        stmt = stmt.filter(Stall.number.ilike(f"%{number.strip()}%"))
    if verification_status is not None:
        stmt = stmt.filter(Stall.verification_status == verification_status.value)
    if is_active is not None:
        stmt = stmt.filter(Stall.is_active == is_active)
    if query:
        pattern = f"%{query.strip()}%"
        stmt = stmt.filter(
            or_(
                Stall.name.ilike(pattern),
                Stall.number.ilike(pattern),
                Stall.category.ilike(pattern),
                Stall.description.ilike(pattern),
            )
        )
    return stmt.order_by(Stall.id.asc()).offset(offset).limit(limit).all()


def get_stall_or_404(db: Session, stall_id: int) -> Stall:
    stall = db.query(Stall).filter(Stall.id == stall_id).first()
    if stall is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Stall not found",
        )
    return stall


def _ensure_category_exists(db: Session, category_id: int | None) -> None:
    if category_id is None:
        return
    if db.query(Category).filter(Category.id == category_id).first() is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Category not found",
        )


def _ensure_unique_stall_number(
    db: Session,
    market_id: int,
    number: str,
    *,
    exclude_stall_id: int | None = None,
) -> None:
    stmt = db.query(Stall).filter(
        Stall.market_id == market_id,
        Stall.number == number,
    )
    if exclude_stall_id is not None:
        stmt = stmt.filter(Stall.id != exclude_stall_id)
    if stmt.first() is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Stall number '{number}' is already registered in this market",
        )


def create_stall(
    db: Session,
    payload: StallCreate,
    *,
    owner_id: int | None = None,
) -> Stall:
    if db.query(Market).filter(Market.id == payload.market_id).first() is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Market not found",
        )
    _ensure_category_exists(db, payload.category_id)
    _ensure_unique_stall_number(db, payload.market_id, payload.number)

    stall = Stall(
        **payload.model_dump(),
        owner_id=owner_id,
        verification_status=StallVerificationStatus.PENDING.value,
    )
    db.add(stall)
    db.commit()
    db.refresh(stall)
    return stall


def update_stall(
    db: Session,
    stall_id: int,
    payload: StallUpdate,
    actor: User,
) -> Stall:
    stall = get_stall_or_404(db, stall_id)
    if actor.role != UserRole.ADMINISTRATOR.value and stall.owner_id != actor.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only the stall owner or an administrator can update this stall",
        )

    updates = payload.model_dump(exclude_unset=True)
    if "category_id" in updates:
        _ensure_category_exists(db, updates["category_id"])
    if "number" in updates and updates["number"] is not None:
        _ensure_unique_stall_number(
            db,
            stall.market_id,
            updates["number"],
            exclude_stall_id=stall.id,
        )

    for field, value in updates.items():
        setattr(stall, field, value)

    db.commit()
    db.refresh(stall)
    return stall


def update_verification_status(
    db: Session,
    stall_id: int,
    payload: StallVerificationUpdate,
) -> Stall:
    stall = get_stall_or_404(db, stall_id)
    stall.verification_status = payload.verification_status.value
    stall.verification_note = payload.verification_note
    db.commit()
    db.refresh(stall)
    return stall
