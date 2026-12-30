from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session

from ..models.market import Market
from ..schemas.market import (
    MarketAddressUpdate,
    MarketCreate,
    MarketScheduleUpdate,
    MarketUpdate,
)


def list_markets(
    db: Session,
    *,
    query: str | None = None,
    day: str | None = None,
    city: str | None = None,
    is_open: bool | None = None,
    min_stalls: int | None = None,
    limit: int = 50,
    offset: int = 0,
) -> list[Market]:
    stmt = db.query(Market)
    if query:
        pattern = f"%{query.strip()}%"
        stmt = stmt.filter(
            or_(
                Market.name.ilike(pattern),
                Market.location.ilike(pattern),
                Market.address.ilike(pattern),
                Market.city.ilike(pattern),
                Market.day_of_week.ilike(pattern),
                Market.operating_days.ilike(pattern),
            )
        )
    if day:
        day_pattern = f"%{day.strip()}%"
        stmt = stmt.filter(
            or_(
                Market.day_of_week.ilike(day_pattern),
                Market.operating_days.ilike(day_pattern),
            )
        )
    if city:
        stmt = stmt.filter(Market.city.ilike(f"%{city.strip()}%"))
    if is_open is not None:
        stmt = stmt.filter(Market.is_open == is_open)
    if min_stalls is not None:
        stmt = stmt.filter(Market.stall_count >= min_stalls)

    return stmt.order_by(Market.id.asc()).offset(offset).limit(limit).all()


def get_market_or_404(db: Session, market_id: int) -> Market:
    market = db.query(Market).filter(Market.id == market_id).first()
    if market is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Market not found",
        )
    return market


def create_market(db: Session, payload: MarketCreate) -> Market:
    market = Market(**payload.model_dump())
    db.add(market)
    db.commit()
    db.refresh(market)
    return market


def update_market(db: Session, market_id: int, payload: MarketUpdate) -> Market:
    market = get_market_or_404(db, market_id)
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(market, field, value)
    db.commit()
    db.refresh(market)
    return market


def update_market_address(
    db: Session,
    market_id: int,
    payload: MarketAddressUpdate,
) -> Market:
    market = get_market_or_404(db, market_id)
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(market, field, value)
    db.commit()
    db.refresh(market)
    return market


def update_market_schedule(
    db: Session,
    market_id: int,
    payload: MarketScheduleUpdate,
) -> Market:
    market = get_market_or_404(db, market_id)
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(market, field, value)
    db.commit()
    db.refresh(market)
    return market


def delete_market(db: Session, market_id: int) -> None:
    market = get_market_or_404(db, market_id)
    db.delete(market)
    db.commit()
