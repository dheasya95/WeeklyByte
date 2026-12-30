from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import require_administrator
from ..models.user import User
from ..schemas.announcement import (
    AnnouncementCreate,
    AnnouncementResponse,
    AnnouncementUpdate,
)
from ..services import announcement_service

router = APIRouter(prefix="/announcements", tags=["announcements"])


@router.get("", response_model=list[AnnouncementResponse])
def list_announcements(
    market_id: int | None = Query(default=None, description="Filter by market ID"),
    include_global: bool = Query(
        default=True,
        description="Include global announcements when filtering by market_id",
    ),
    active_only: bool = Query(default=True),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> list[AnnouncementResponse]:
    items = announcement_service.list_announcements(
        db,
        market_id=market_id,
        include_global=include_global,
        active_only=active_only,
        limit=limit,
        offset=offset,
    )
    return [AnnouncementResponse.model_validate(item) for item in items]


@router.get("/{announcement_id}", response_model=AnnouncementResponse)
def get_announcement(
    announcement_id: int,
    db: Session = Depends(get_db),
) -> AnnouncementResponse:
    item = announcement_service.get_announcement_or_404(db, announcement_id)
    return AnnouncementResponse.model_validate(item)


@router.post(
    "",
    response_model=AnnouncementResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_announcement(
    payload: AnnouncementCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_administrator),
) -> AnnouncementResponse:
    item = announcement_service.create_announcement(db, payload, current_user.id)
    return AnnouncementResponse.model_validate(item)


@router.patch("/{announcement_id}", response_model=AnnouncementResponse)
def update_announcement(
    announcement_id: int,
    payload: AnnouncementUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> AnnouncementResponse:
    item = announcement_service.update_announcement(db, announcement_id, payload)
    return AnnouncementResponse.model_validate(item)


@router.delete("/{announcement_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_announcement(
    announcement_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(require_administrator),
) -> Response:
    announcement_service.delete_announcement(db, announcement_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
