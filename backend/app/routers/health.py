from fastapi import APIRouter

from ..core.config import settings
from ..schemas.calculator import HealthResponse

router = APIRouter(tags=["meta"])


@router.get("/")
def root() -> dict[str, str]:
    return {"message": f"{settings.app_name} is running", "docs": "/docs"}


@router.get("/health", response_model=HealthResponse)
def health_check() -> HealthResponse:
    return HealthResponse(
        status="ok",
        service=settings.app_name,
        version=settings.app_version,
        environment=settings.environment,
    )
