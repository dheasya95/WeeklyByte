from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from ..core.database import get_db
from ..core.security import get_current_user
from ..models.user import User
from ..schemas.favorite import (
    ClearResultResponse,
    FavoriteStallResponse,
    FavoriteStatusResponse,
)
from ..services import favorite_service

router = APIRouter(prefix="/favorites", tags=["favorites"])


@router.get("/stalls", response_model=list[FavoriteStallResponse])
def list_favorite_stalls(
    market_id: int | None = Query(default=None, description="Filter by market ID"),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[FavoriteStallResponse]:
    favorites = favorite_service.list_favorite_stalls(
        db,
        current_user.id,
        market_id=market_id,
        limit=limit,
        offset=offset,
    )
    return [FavoriteStallResponse.model_validate(fav) for fav in favorites]


@router.get("/stalls/{stall_id}/status", response_model=FavoriteStatusResponse)
def get_favorite_status(
    stall_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> FavoriteStatusResponse:
    return FavoriteStatusResponse(
        stall_id=stall_id,
        is_favorite=favorite_service.is_stall_favorited(db, current_user.id, stall_id),
    )


@router.post(
    "/stalls/{stall_id}",
    response_model=FavoriteStallResponse,
    status_code=status.HTTP_201_CREATED,
)
def add_favorite_stall(
    stall_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> FavoriteStallResponse:
    favorite = favorite_service.add_favorite_stall(db, current_user.id, stall_id)
    return FavoriteStallResponse.model_validate(favorite)


@router.delete("/stalls/{stall_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_favorite_stall(
    stall_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Response:
    favorite_service.remove_favorite_stall(db, current_user.id, stall_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.delete("/stalls", response_model=ClearResultResponse)
def clear_favorite_stalls(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ClearResultResponse:
    deleted = favorite_service.clear_favorite_stalls(db, current_user.id)
    return ClearResultResponse(deleted_count=deleted)
