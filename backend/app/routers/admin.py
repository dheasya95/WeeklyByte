from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_administrator
from ..models.stall import StallVerificationStatus
from ..models.user import User, UserRole
from ..schemas.admin import (
    AdminApprovalAction,
    AdminOverviewResponse,
    AdminUserStatusUpdate,
)
from ..schemas.auth import RoleUpdateRequest, UserResponse
from ..schemas.market import MarketCreate, MarketResponse, MarketUpdate
from ..schemas.product import ProductAvailabilityUpdate, ProductResponse
from ..schemas.stall import StallResponse
from ..services import (
    admin_service,
    auth_service,
    market_service,
    product_service,
    stall_service,
)

router = APIRouter(
    prefix="/admin",
    tags=["admin"],
    dependencies=[Depends(require_administrator)],
)


@router.get("/overview", response_model=AdminOverviewResponse)
def get_overview(db: Session = Depends(get_db)) -> AdminOverviewResponse:
    return admin_service.get_overview(db)


# --- User management & shopkeeper account approvals ---


@router.get("/users", response_model=list[UserResponse])
def list_users(
    role: UserRole | None = Query(default=None),
    is_active: bool | None = Query(default=None),
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[UserResponse]:
    users = admin_service.list_users(
        db,
        role=role,
        is_active=is_active,
        limit=limit,
        offset=offset,
    )
    return [UserResponse.model_validate(u) for u in users]


@router.patch("/users/{user_id}/role", response_model=UserResponse)
def update_user_role(
    user_id: int,
    payload: RoleUpdateRequest,
    db: Session = Depends(get_db),
) -> UserResponse:
    user = auth_service.update_user_role(db, user_id, payload.role)
    return UserResponse.model_validate(user)


@router.patch("/users/{user_id}/status", response_model=UserResponse)
def update_user_status(
    user_id: int,
    payload: AdminUserStatusUpdate,
    db: Session = Depends(get_db),
    current_admin: User = Depends(require_administrator),
) -> UserResponse:
    user = admin_service.set_user_active_status(
        db,
        user_id,
        is_active=payload.is_active,
        actor_id=current_admin.id,
    )
    return UserResponse.model_validate(user)


@router.post("/users/{user_id}/approve-shopkeeper", response_model=UserResponse)
def approve_shopkeeper_user(
    user_id: int,
    db: Session = Depends(get_db),
) -> UserResponse:
    user = admin_service.approve_shopkeeper_user(db, user_id)
    return UserResponse.model_validate(user)


# --- Shopkeeper stall approvals & stall management ---


@router.get("/approvals/stalls", response_model=list[StallResponse])
def list_pending_stall_approvals(
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[StallResponse]:
    stalls = admin_service.list_pending_stall_approvals(
        db,
        limit=limit,
        offset=offset,
    )
    return [StallResponse.model_validate(s) for s in stalls]


@router.post("/approvals/stalls/{stall_id}/approve", response_model=StallResponse)
def approve_stall(
    stall_id: int,
    payload: AdminApprovalAction,
    db: Session = Depends(get_db),
) -> StallResponse:
    stall = admin_service.decide_stall_approval(
        db,
        stall_id,
        decision=StallVerificationStatus.VERIFIED,
        note=payload.note,
    )
    return StallResponse.model_validate(stall)


@router.post("/approvals/stalls/{stall_id}/reject", response_model=StallResponse)
def reject_stall(
    stall_id: int,
    payload: AdminApprovalAction,
    db: Session = Depends(get_db),
) -> StallResponse:
    stall = admin_service.decide_stall_approval(
        db,
        stall_id,
        decision=StallVerificationStatus.REJECTED,
        note=payload.note,
    )
    return StallResponse.model_validate(stall)


@router.get("/stalls", response_model=list[StallResponse])
def list_all_stalls(
    market_id: int | None = Query(default=None),
    verification_status: StallVerificationStatus | None = Query(default=None),
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[StallResponse]:
    stalls = stall_service.list_stalls(
        db,
        market_id=market_id,
        verification_status=verification_status,
        limit=limit,
        offset=offset,
    )
    return [StallResponse.model_validate(s) for s in stalls]


@router.delete("/stalls/{stall_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_stall(stall_id: int, db: Session = Depends(get_db)) -> Response:
    admin_service.delete_stall(db, stall_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


# --- Market management ---


@router.get("/markets", response_model=list[MarketResponse])
def list_all_markets(
    q: str | None = Query(default=None),
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[MarketResponse]:
    markets = market_service.list_markets(db, query=q, limit=limit, offset=offset)
    return [MarketResponse.model_validate(m) for m in markets]


@router.post("/markets", response_model=MarketResponse, status_code=status.HTTP_201_CREATED)
def create_market(
    payload: MarketCreate,
    db: Session = Depends(get_db),
) -> MarketResponse:
    market = market_service.create_market(db, payload)
    return MarketResponse.model_validate(market)


@router.patch("/markets/{market_id}", response_model=MarketResponse)
def update_market(
    market_id: int,
    payload: MarketUpdate,
    db: Session = Depends(get_db),
) -> MarketResponse:
    market = market_service.update_market(db, market_id, payload)
    return MarketResponse.model_validate(market)


@router.delete("/markets/{market_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_market(market_id: int, db: Session = Depends(get_db)) -> Response:
    market_service.delete_market(db, market_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


# --- Product management ---


@router.get("/products", response_model=list[ProductResponse])
def list_all_products(
    stall_id: int | None = Query(default=None),
    market_id: int | None = Query(default=None),
    is_available: bool | None = Query(default=None),
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[ProductResponse]:
    products = product_service.list_products(
        db,
        stall_id=stall_id,
        market_id=market_id,
        is_available=is_available,
        limit=limit,
        offset=offset,
    )
    return [ProductResponse.model_validate(p) for p in products]


@router.patch("/products/{product_id}/availability", response_model=ProductResponse)
def set_product_availability(
    product_id: int,
    payload: ProductAvailabilityUpdate,
    db: Session = Depends(get_db),
    current_admin: User = Depends(require_administrator),
) -> ProductResponse:
    product = product_service.update_product_availability(
        db,
        product_id,
        payload.is_available,
        current_admin,
    )
    return ProductResponse.model_validate(product)


@router.delete("/products/{product_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_product(
    product_id: int,
    db: Session = Depends(get_db),
    current_admin: User = Depends(require_administrator),
) -> Response:
    product_service.delete_product(db, product_id, current_admin)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
