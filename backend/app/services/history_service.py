from datetime import UTC, datetime

from fastapi import HTTPException, status
from sqlalchemy.orm import Session, joinedload

from ..models.market import Market
from ..models.recently_viewed import RecentlyViewed
from ..models.stall import Stall
from ..schemas.history import HistoryItemType, HistoryRecordCreate


def record_view(
    db: Session,
    user_id: int,
    payload: HistoryRecordCreate,
) -> RecentlyViewed:
    if payload.stall_id is not None:
        if db.query(Stall.id).filter(Stall.id == payload.stall_id).first() is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Stall not found",
            )
        existing = (
            db.query(RecentlyViewed)
            .filter(
                RecentlyViewed.user_id == user_id,
                RecentlyViewed.stall_id == payload.stall_id,
            )
            .first()
        )
    else:
        if db.query(Market.id).filter(Market.id == payload.market_id).first() is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Market not found",
            )
        existing = (
            db.query(RecentlyViewed)
            .filter(
                RecentlyViewed.user_id == user_id,
                RecentlyViewed.market_id == payload.market_id,
            )
            .first()
        )

    now = datetime.now(UTC)
    if existing is not None:
        existing.view_count += 1
        existing.viewed_at = now
        record = existing
    else:
        record = RecentlyViewed(
            user_id=user_id,
            stall_id=payload.stall_id,
            market_id=payload.market_id,
            view_count=1,
            viewed_at=now,
        )
        db.add(record)

    db.commit()
    db.refresh(record)
    return (
        db.query(RecentlyViewed)
        .options(joinedload(RecentlyViewed.market), joinedload(RecentlyViewed.stall))
        .filter(RecentlyViewed.id == record.id)
        .one()
    )


def list_history(
    db: Session,
    user_id: int,
    *,
    item_type: HistoryItemType | None = None,
    limit: int = 50,
    offset: int = 0,
) -> list[RecentlyViewed]:
    stmt = (
        db.query(RecentlyViewed)
        .options(joinedload(RecentlyViewed.market), joinedload(RecentlyViewed.stall))
        .filter(RecentlyViewed.user_id == user_id)
    )
    if item_type == "stall":
        stmt = stmt.filter(RecentlyViewed.stall_id.is_not(None))
    elif item_type == "market":
        stmt = stmt.filter(RecentlyViewed.market_id.is_not(None))

    return (
        stmt.order_by(RecentlyViewed.viewed_at.desc(), RecentlyViewed.id.desc())
        .offset(offset)
        .limit(limit)
        .all()
    )


def delete_history_record(db: Session, user_id: int, record_id: int) -> None:
    record = (
        db.query(RecentlyViewed)
        .filter(RecentlyViewed.id == record_id, RecentlyViewed.user_id == user_id)
        .first()
    )
    if record is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="History record not found",
        )
    db.delete(record)
    db.commit()


def clear_history(
    db: Session,
    user_id: int,
    *,
    item_type: HistoryItemType | None = None,
) -> int:
    stmt = db.query(RecentlyViewed).filter(RecentlyViewed.user_id == user_id)
    if item_type == "stall":
        stmt = stmt.filter(RecentlyViewed.stall_id.is_not(None))
    elif item_type == "market":
        stmt = stmt.filter(RecentlyViewed.market_id.is_not(None))
    deleted = stmt.delete(synchronize_session=False)
    db.commit()
    return int(deleted)
