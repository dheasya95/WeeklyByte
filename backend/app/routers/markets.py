from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_administrator
from ..models.user import User
from ..schemas.market import MarketCreate, MarketResponse, MarketUpdate
from ..services import market_service

router = APIRouter(prefix="/markets", tags=["markets"])


@router.get("", response_model=list[MarketResponse])
def list_markets(
    q: str | None = Query(default=None, description="Search by name, location, or day"),
    db: Session = Depends(get_db),
) -> list[MarketResponse]:
    markets = market_service.list_markets(db, query=q)
    return [MarketResponse.model_validate(m) for m in markets]


@router.get("/{market_id}", response_model=MarketResponse)
def get_market(market_id: int, db: Session = Depends(get_db)) -> MarketResponse:
    market = market_service.get_market_or_404(db, market_id)
    return MarketResponse.model_validate(market)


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
