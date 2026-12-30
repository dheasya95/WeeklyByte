from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..models.market import Market
from ..models.stall import Stall
from ..schemas.stall import StallCreate


def list_stalls(db: Session, market_id: int | None = None) -> list[Stall]:
    stmt = db.query(Stall)
    if market_id is not None:
        stmt = stmt.filter(Stall.market_id == market_id)
    return stmt.order_by(Stall.id.asc()).all()


def create_stall(db: Session, payload: StallCreate) -> Stall:
    market = db.query(Market).filter(Market.id == payload.market_id).first()
    if market is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Market not found",
        )
    stall = Stall(**payload.model_dump())
    db.add(stall)
    db.commit()
    db.refresh(stall)
    return stall
