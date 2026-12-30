from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import get_current_user
from ..models.user import User
from ..schemas.favorite import ClearResultResponse
from ..schemas.history import (
    HistoryItemType,
    HistoryRecordCreate,
    HistoryRecordResponse,
)
from ..services import history_service

router = APIRouter(prefix="/history", tags=["history"])


@router.get("", response_model=list[HistoryRecordResponse])
def list_history(
    item_type: HistoryItemType | None = Query(
        default=None,
        description="Filter by 'stall' or 'market'",
    ),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[HistoryRecordResponse]:
    records = history_service.list_history(
        db,
        current_user.id,
        item_type=item_type,
        limit=limit,
        offset=offset,
    )
    return [HistoryRecordResponse.model_validate(record) for record in records]


@router.post(
    "",
    response_model=HistoryRecordResponse,
    status_code=status.HTTP_201_CREATED,
)
def record_view(
    payload: HistoryRecordCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> HistoryRecordResponse:
    record = history_service.record_view(db, current_user.id, payload)
    return HistoryRecordResponse.model_validate(record)


@router.delete("/{record_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_history_record(
    record_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Response:
    history_service.delete_history_record(db, current_user.id, record_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.delete("", response_model=ClearResultResponse)
def clear_history(
    item_type: HistoryItemType | None = Query(
        default=None,
        description="Optional filter to clear only 'stall' or 'market' records",
    ),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ClearResultResponse:
    deleted = history_service.clear_history(db, current_user.id, item_type=item_type)
    return ClearResultResponse(deleted_count=deleted)
