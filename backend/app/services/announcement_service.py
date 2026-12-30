from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..models.announcement import Announcement
from ..models.market import Market
from ..schemas.announcement import AnnouncementCreate, AnnouncementUpdate


def _ensure_market_exists(db: Session, market_id: int | None) -> None:
    if market_id is None:
        return
    if db.query(Market.id).filter(Market.id == market_id).first() is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Market not found",
        )


def list_announcements(
    db: Session,
    *,
    market_id: int | None = None,
    include_global: bool = True,
    active_only: bool = True,
    limit: int = 50,
    offset: int = 0,
) -> list[Announcement]:
    stmt = db.query(Announcement)
    if active_only:
        stmt = stmt.filter(Announcement.is_active.is_(True))
    if market_id is not None:
        if include_global:
            stmt = stmt.filter(
                (Announcement.market_id == market_id)
                | (Announcement.market_id.is_(None))
            )
        else:
            stmt = stmt.filter(Announcement.market_id == market_id)
    return (
        stmt.order_by(Announcement.published_at.desc(), Announcement.id.desc())
        .offset(offset)
        .limit(limit)
        .all()
    )


def get_announcement_or_404(db: Session, announcement_id: int) -> Announcement:
    announcement = (
        db.query(Announcement).filter(Announcement.id == announcement_id).first()
    )
    if announcement is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Announcement not found",
        )
    return announcement


def create_announcement(
    db: Session,
    payload: AnnouncementCreate,
    author_id: int,
) -> Announcement:
    _ensure_market_exists(db, payload.market_id)
    announcement = Announcement(
        **payload.model_dump(),
        author_id=author_id,
    )
    db.add(announcement)
    db.commit()
    db.refresh(announcement)
    return announcement


def update_announcement(
    db: Session,
    announcement_id: int,
    payload: AnnouncementUpdate,
) -> Announcement:
    announcement = get_announcement_or_404(db, announcement_id)
    updates = payload.model_dump(exclude_unset=True)
    if "market_id" in updates:
        _ensure_market_exists(db, updates["market_id"])
    for field, value in updates.items():
        setattr(announcement, field, value)
    db.commit()
    db.refresh(announcement)
    return announcement


def delete_announcement(db: Session, announcement_id: int) -> None:
    announcement = get_announcement_or_404(db, announcement_id)
    db.delete(announcement)
    db.commit()
