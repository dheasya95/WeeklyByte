from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..models.feedback import Feedback, FeedbackStatus, FeedbackType
from ..models.market import Market
from ..models.stall import Stall
from ..schemas.feedback import (
    FeedbackCreate,
    FeedbackStatusUpdate,
    IncorrectStallReportCreate,
    MissingShopReportCreate,
)


def _ensure_market_exists(db: Session, market_id: int | None) -> None:
    if market_id is None:
        return
    if db.query(Market.id).filter(Market.id == market_id).first() is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Market not found",
        )


def _get_stall_or_404(db: Session, stall_id: int) -> Stall:
    stall = db.query(Stall).filter(Stall.id == stall_id).first()
    if stall is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Stall not found",
        )
    return stall


def create_feedback(db: Session, user_id: int, payload: FeedbackCreate) -> Feedback:
    _ensure_market_exists(db, payload.market_id)
    market_id = payload.market_id
    if payload.stall_id is not None:
        stall = _get_stall_or_404(db, payload.stall_id)
        if market_id is None:
            market_id = stall.market_id

    record = Feedback(
        user_id=user_id,
        market_id=market_id,
        stall_id=payload.stall_id,
        feedback_type=FeedbackType.GENERAL_FEEDBACK.value,
        status=FeedbackStatus.OPEN.value,
        rating=payload.rating,
        comment=payload.comment,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def create_incorrect_stall_report(
    db: Session,
    user_id: int,
    payload: IncorrectStallReportCreate,
) -> Feedback:
    stall = _get_stall_or_404(db, payload.stall_id)
    record = Feedback(
        user_id=user_id,
        market_id=stall.market_id,
        stall_id=stall.id,
        feedback_type=FeedbackType.INCORRECT_STALL_REPORT.value,
        status=FeedbackStatus.OPEN.value,
        rating=None,
        comment=payload.comment,
        reported_stall_number=payload.reported_stall_number,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def create_missing_shop_report(
    db: Session,
    user_id: int,
    payload: MissingShopReportCreate,
) -> Feedback:
    _ensure_market_exists(db, payload.market_id)
    record = Feedback(
        user_id=user_id,
        market_id=payload.market_id,
        stall_id=None,
        feedback_type=FeedbackType.MISSING_SHOP_REPORT.value,
        status=FeedbackStatus.OPEN.value,
        rating=None,
        comment=payload.comment,
        reported_shop_name=payload.reported_shop_name.strip(),
        reported_stall_number=payload.reported_stall_number,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def list_feedback(
    db: Session,
    *,
    feedback_type: FeedbackType | None = None,
    status_filter: FeedbackStatus | None = None,
    market_id: int | None = None,
    stall_id: int | None = None,
    user_id: int | None = None,
    limit: int = 50,
    offset: int = 0,
) -> list[Feedback]:
    stmt = db.query(Feedback)
    if feedback_type is not None:
        stmt = stmt.filter(Feedback.feedback_type == feedback_type.value)
    if status_filter is not None:
        stmt = stmt.filter(Feedback.status == status_filter.value)
    if market_id is not None:
        stmt = stmt.filter(Feedback.market_id == market_id)
    if stall_id is not None:
        stmt = stmt.filter(Feedback.stall_id == stall_id)
    if user_id is not None:
        stmt = stmt.filter(Feedback.user_id == user_id)
    return (
        stmt.order_by(Feedback.created_at.desc(), Feedback.id.desc())
        .offset(offset)
        .limit(limit)
        .all()
    )


def update_feedback_status(
    db: Session,
    feedback_id: int,
    payload: FeedbackStatusUpdate,
) -> Feedback:
    record = db.query(Feedback).filter(Feedback.id == feedback_id).first()
    if record is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Feedback or report not found",
        )
    record.status = payload.status.value
    record.resolution_note = payload.resolution_note
    db.commit()
    db.refresh(record)
    return record
