from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from . import models  # noqa: F401 - ensure ORM models are registered on Base.metadata
from .core.config import settings
from .core.database import Base, engine
from .routers import (
    admin,
    announcements,
    auth,
    calculator,
    favorites,
    feedback,
    health,
    history,
    markets,
    products,
    profile,
    stalls,
)


@asynccontextmanager
async def lifespan(_: FastAPI) -> AsyncIterator[None]:
    Base.metadata.create_all(bind=engine)
    yield


def create_app() -> FastAPI:
    application = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
        description="Modular FastAPI backend for WeeklyByte with SQLAlchemy, Pydantic, and JWT auth.",
        lifespan=lifespan,
    )

    application.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    application.include_router(health.router)
    application.include_router(auth.router, prefix=settings.api_prefix)
    application.include_router(profile.router, prefix=settings.api_prefix)
    application.include_router(admin.router, prefix=settings.api_prefix)
    application.include_router(markets.router, prefix=settings.api_prefix)
    application.include_router(stalls.router, prefix=settings.api_prefix)
    application.include_router(products.router, prefix=settings.api_prefix)
    application.include_router(favorites.router, prefix=settings.api_prefix)
    application.include_router(history.router, prefix=settings.api_prefix)
    application.include_router(feedback.router, prefix=settings.api_prefix)
    application.include_router(announcements.router, prefix=settings.api_prefix)
    application.include_router(calculator.router, prefix=settings.api_prefix)
    return application


app = create_app()
