from decimal import Decimal

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_shopkeeper_or_admin
from ..models.user import User
from ..schemas.product import (
    ProductAvailabilityUpdate,
    ProductCreate,
    ProductPriceUpdate,
    ProductResponse,
    ProductUpdate,
)
from ..services import product_service

router = APIRouter(prefix="/products", tags=["products"])


@router.get("", response_model=list[ProductResponse])
def list_products(
    stall_id: int | None = Query(default=None, description="Filter by stall ID"),
    market_id: int | None = Query(default=None, description="Filter by market ID"),
    category_id: int | None = Query(default=None, description="Filter by category ID"),
    q: str | None = Query(
        default=None,
        description="Search by product name, description, or unit",
    ),
    min_price: Decimal | None = Query(default=None, ge=0),
    max_price: Decimal | None = Query(default=None, ge=0),
    is_available: bool | None = Query(default=None, description="Filter by availability"),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[ProductResponse]:
    products = product_service.list_products(
        db,
        stall_id=stall_id,
        market_id=market_id,
        category_id=category_id,
        query=q,
        min_price=min_price,
        max_price=max_price,
        is_available=is_available,
        limit=limit,
        offset=offset,
    )
    return [ProductResponse.model_validate(p) for p in products]


@router.get("/{product_id}", response_model=ProductResponse)
def get_product(product_id: int, db: Session = Depends(get_db)) -> ProductResponse:
    product = product_service.get_product_or_404(db, product_id)
    return ProductResponse.model_validate(product)


@router.post("", response_model=ProductResponse, status_code=status.HTTP_201_CREATED)
def create_product(
    payload: ProductCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> ProductResponse:
    product = product_service.create_product(db, payload, current_user)
    return ProductResponse.model_validate(product)


@router.patch("/{product_id}", response_model=ProductResponse)
def update_product(
    product_id: int,
    payload: ProductUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> ProductResponse:
    product = product_service.update_product(db, product_id, payload, current_user)
    return ProductResponse.model_validate(product)


@router.patch("/{product_id}/price", response_model=ProductResponse)
def update_product_price(
    product_id: int,
    payload: ProductPriceUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> ProductResponse:
    product = product_service.update_product_price(db, product_id, payload, current_user)
    return ProductResponse.model_validate(product)


@router.patch("/{product_id}/availability", response_model=ProductResponse)
def update_product_availability(
    product_id: int,
    payload: ProductAvailabilityUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> ProductResponse:
    product = product_service.update_product_availability(
        db,
        product_id,
        payload.is_available,
        current_user,
    )
    return ProductResponse.model_validate(product)


@router.delete("/{product_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_product(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_shopkeeper_or_admin),
) -> Response:
    product_service.delete_product(db, product_id, current_user)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
