from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_shopkeeper_or_admin
from ..models.user import User
from ..schemas.stall import StallCreate, StallResponse
from ..services import stall_service

router = APIRouter(prefix="/stalls", tags=["stalls"])


@router.get("", response_model=list[StallResponse])
def list_stalls(
    market_id: int | None = Query(default=None, description="Filter stalls by market ID"),
    db: Session = Depends(get_db),
) -> list[StallResponse]:
    stalls = stall_service.list_stalls(db, market_id=market_id)
    return [StallResponse.model_validate(s) for s in stalls]


@router.post("", response_model=StallResponse, status_code=status.HTTP_201_CREATED)
def create_stall(
    payload: StallCreate,
    db: Session = Depends(get_db),
    _: User = Depends(require_shopkeeper_or_admin),
) -> StallResponse:
    stall = stall_service.create_stall(db, payload)
    return StallResponse.model_validate(stall)
