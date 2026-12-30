from fastapi import HTTPException, status
from sqlalchemy.orm import Session, joinedload

from ..models.favorite import Favorite
from ..models.stall import Stall


def list_favorite_stalls(
    db: Session,
    user_id: int,
    *,
    market_id: int | None = None,
    limit: int = 50,
    offset: int = 0,
) -> list[Favorite]:
    stmt = (
        db.query(Favorite)
        .options(joinedload(Favorite.stall))
        .filter(Favorite.user_id == user_id, Favorite.stall_id.is_not(None))
    )
    if market_id is not None:
        stmt = stmt.join(Stall, Favorite.stall_id == Stall.id).filter(
            Stall.market_id == market_id
        )
    return stmt.order_by(Favorite.created_at.desc()).offset(offset).limit(limit).all()


def is_stall_favorited(db: Session, user_id: int, stall_id: int) -> bool:
    return (
        db.query(Favorite.id)
        .filter(Favorite.user_id == user_id, Favorite.stall_id == stall_id)
        .first()
        is not None
    )


def add_favorite_stall(db: Session, user_id: int, stall_id: int) -> Favorite:
    stall = db.query(Stall).filter(Stall.id == stall_id).first()
    if stall is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Stall not found",
        )
    existing = (
        db.query(Favorite)
        .options(joinedload(Favorite.stall))
        .filter(Favorite.user_id == user_id, Favorite.stall_id == stall_id)
        .first()
    )
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Stall is already in favorites",
        )

    favorite = Favorite(user_id=user_id, stall_id=stall_id, market_id=None)
    db.add(favorite)
    db.commit()
    db.refresh(favorite)
    return (
        db.query(Favorite)
        .options(joinedload(Favorite.stall))
        .filter(Favorite.id == favorite.id)
        .one()
    )


def remove_favorite_stall(db: Session, user_id: int, stall_id: int) -> None:
    favorite = (
        db.query(Favorite)
        .filter(Favorite.user_id == user_id, Favorite.stall_id == stall_id)
        .first()
    )
    if favorite is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Favorite stall not found",
        )
    db.delete(favorite)
    db.commit()


def clear_favorite_stalls(db: Session, user_id: int) -> int:
    deleted = (
        db.query(Favorite)
        .filter(Favorite.user_id == user_id, Favorite.stall_id.is_not(None))
        .delete(synchronize_session=False)
    )
    db.commit()
    return int(deleted)
