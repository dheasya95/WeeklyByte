from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_administrator
from ..models.user import User
from ..schemas.market import (
    MarketAddressResponse,
    MarketAddressUpdate,
    MarketCreate,
    MarketResponse,
    MarketScheduleResponse,
    MarketScheduleUpdate,
    MarketUpdate,
)
from ..services import market_service

router = APIRouter(prefix="/markets", tags=["markets"])


@router.get("", response_model=list[MarketResponse])
def list_markets(
    q: str | None = Query(
        default=None,
        description="Search by name, location, address, city, or operating day",
    ),
    day: str | None = Query(default=None, description="Filter by operation day"),
    city: str | None = Query(default=None, description="Filter by city"),
    is_open: bool | None = Query(default=None, description="Filter by open status"),
    min_stalls: int | None = Query(
        default=None,
        ge=0,
        description="Filter markets with at least this many stalls",
    ),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[MarketResponse]:
    markets = market_service.list_markets(
        db,
        query=q,
        day=day,
        city=city,
        is_open=is_open,
        min_stalls=min_stalls,
        limit=limit,
        offset=offset,
    )
    return [MarketResponse.model_validate(m) for m in markets]


@router.get("/{market_id}", response_model=MarketResponse)
def get_market(market_id: int, db: Session = Depends(get_db)) -> MarketResponse:
    market = market_service.get_market_or_404(db, market_id)
    return MarketResponse.model_validate(market)


@router.get("/{market_id}/address", response_model=MarketAddressResponse)
def get_market_address(
    market_id: int,
    db: Session = Depends(get_db),
) -> MarketAddressResponse:
    market = market_service.get_market_or_404(db, market_id)
    return MarketAddressResponse(
        market_id=market.id,
        name=market.name,
        location=market.location,
        address=market.address,
        city=market.city,
        state=market.state,
        postal_code=market.postal_code,
    )


@router.patch("/{market_id}/address", response_model=MarketAddressResponse)
def update_market_address(
    market_id: int,
    payload: MarketAddressUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> MarketAddressResponse:
    market = market_service.update_market_address(db, market_id, payload)
    return MarketAddressResponse(
        market_id=market.id,
        name=market.name,
        location=market.location,
        address=market.address,
        city=market.city,
        state=market.state,
        postal_code=market.postal_code,
    )


@router.get("/{market_id}/schedule", response_model=MarketScheduleResponse)
def get_market_schedule(
    market_id: int,
    db: Session = Depends(get_db),
) -> MarketScheduleResponse:
    market = market_service.get_market_or_404(db, market_id)
    return MarketScheduleResponse(
        market_id=market.id,
        name=market.name,
        day_of_week=market.day_of_week,
        operating_days=market.operating_days,
        opening_time=market.opening_time,
        closing_time=market.closing_time,
        is_open=market.is_open,
    )


@router.patch("/{market_id}/schedule", response_model=MarketScheduleResponse)
def update_market_schedule(
    market_id: int,
    payload: MarketScheduleUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> MarketScheduleResponse:
    market = market_service.update_market_schedule(db, market_id, payload)
    return MarketScheduleResponse(
        market_id=market.id,
        name=market.name,
        day_of_week=market.day_of_week,
        operating_days=market.operating_days,
        opening_time=market.opening_time,
        closing_time=market.closing_time,
        is_open=market.is_open,
    )


@router.post("", response_model=MarketResponse, status_code=status.HTTP_201_CREATED)
def create_market(
    payload: MarketCreate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> MarketResponse:
    market = market_service.create_market(db, payload)
    return MarketResponse.model_validate(market)


@router.patch("/{market_id}", response_model=MarketResponse)
def update_market(
    market_id: int,
    payload: MarketUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> MarketResponse:
    market = market_service.update_market(db, market_id, payload)
    return MarketResponse.model_validate(market)


@router.delete("/{market_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_market(
    market_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> Response:
    market_service.delete_market(db, market_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
