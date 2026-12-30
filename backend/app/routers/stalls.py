from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_administrator, require_shopkeeper_or_admin
from ..models.stall import StallVerificationStatus
from ..models.user import User
from ..schemas.stall import (
    CategoryResponse,
    StallCreate,
    StallResponse,
    StallUpdate,
    StallVerificationUpdate,
)
from ..services import stall_service

router = APIRouter(prefix="/stalls", tags=["stalls"])


@router.get("/categories", response_model=list[CategoryResponse])
def list_categories(db: Session = Depends(get_db)) -> list[CategoryResponse]:
    return [CategoryResponse.model_validate(c) for c in stall_service.list_categories(db)]


@router.get("", response_model=list[StallResponse])
def list_stalls(
    market_id: int | None = Query(default=None, description="Filter stalls by market ID"),
    q: str | None = Query(
        default=None,
        description="Search by stall name, number, category, or description",
    ),
    category: str | None = Query(default=None, description="Filter by category name"),
    category_id: int | None = Query(default=None, description="Filter by category ID"),
    number: str | None = Query(default=None, description="Filter by stall number"),
    verification_status: StallVerificationStatus | None = Query(
        default=None,
        description="Filter by verification status (pending, verified, rejected)",
    ),
    is_active: bool | None = Query(default=None, description="Filter by active status"),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[StallResponse]:
    stalls = stall_service.list_stalls(
        db,
        market_id=market_id,
        query=q,
        category=category,
        category_id=category_id,
        number=number,
        verification_status=verification_status,
        is_active=is_active,
        limit=limit,
        offset=offset,
    )
    return [StallResponse.model_validate(s) for s in stalls]


@router.get("/{stall_id}", response_model=StallResponse)
def get_stall(stall_id: int, db: Session = Depends(get_db)) -> StallResponse:
    stall = stall_service.get_stall_or_404(db, stall_id)
    return StallResponse.model_validate(stall)


@router.post("", response_model=StallResponse, status_code=status.HTTP_201_CREATED)
def register_stall(
    payload: StallCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> StallResponse:
    stall = stall_service.create_stall(db, payload, owner_id=current_user.id)
    return StallResponse.model_validate(stall)


@router.patch("/{stall_id}", response_model=StallResponse)
def update_stall(
    stall_id: int,
    payload: StallUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> StallResponse:
    stall = stall_service.update_stall(db, stall_id, payload, current_user)
    return StallResponse.model_validate(stall)


@router.patch("/{stall_id}/verification", response_model=StallResponse)
def update_stall_verification(
    stall_id: int,
    payload: StallVerificationUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> StallResponse:
    stall = stall_service.update_verification_status(db, stall_id, payload)
    return StallResponse.model_validate(stall)
