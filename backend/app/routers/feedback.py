from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import get_current_user, require_administrator
from ..models.feedback import FeedbackStatus, FeedbackType
from ..models.user import User
from ..schemas.feedback import (
    FeedbackCreate,
    FeedbackResponse,
    FeedbackStatusUpdate,
    IncorrectStallReportCreate,
    MissingShopReportCreate,
)
from ..services import feedback_service

router = APIRouter(prefix="/feedback", tags=["feedback & reports"])


@router.post("", response_model=FeedbackResponse, status_code=status.HTTP_201_CREATED)
def submit_feedback(
    payload: FeedbackCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> FeedbackResponse:
    record = feedback_service.create_feedback(db, current_user.id, payload)
    return FeedbackResponse.model_validate(record)


@router.post(
    "/incorrect-stall",
    response_model=FeedbackResponse,
    status_code=status.HTTP_201_CREATED,
)
def report_incorrect_stall(
    payload: IncorrectStallReportCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> FeedbackResponse:
    record = feedback_service.create_incorrect_stall_report(
        db,
        current_user.id,
        payload,
    )
    return FeedbackResponse.model_validate(record)


@router.post(
    "/missing-shop",
    response_model=FeedbackResponse,
    status_code=status.HTTP_201_CREATED,
)
def report_missing_shop(
    payload: MissingShopReportCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> FeedbackResponse:
    record = feedback_service.create_missing_shop_report(
        db,
        current_user.id,
        payload,
    )
    return FeedbackResponse.model_validate(record)


@router.get("/mine", response_model=list[FeedbackResponse])
def list_my_feedback(
    feedback_type: FeedbackType | None = Query(default=None),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[FeedbackResponse]:
    items = feedback_service.list_feedback(
        db,
        feedback_type=feedback_type,
        user_id=current_user.id,
        limit=limit,
        offset=offset,
    )
    return [FeedbackResponse.model_validate(item) for item in items]


@router.get("", response_model=list[FeedbackResponse])
def list_all_feedback(
    feedback_type: FeedbackType | None = Query(default=None),
    status_filter: FeedbackStatus | None = Query(default=None, alias="status"),
    market_id: int | None = Query(default=None),
    stall_id: int | None = Query(default=None),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> list[FeedbackResponse]:
    items = feedback_service.list_feedback(
        db,
        feedback_type=feedback_type,
        status_filter=status_filter,
        market_id=market_id,
        stall_id=stall_id,
        limit=limit,
        offset=offset,
    )
    return [FeedbackResponse.model_validate(item) for item in items]


@router.patch("/{feedback_id}/status", response_model=FeedbackResponse)
def update_feedback_status(
    feedback_id: int,
    payload: FeedbackStatusUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> FeedbackResponse:
    record = feedback_service.update_feedback_status(db, feedback_id, payload)
    return FeedbackResponse.model_validate(record)
