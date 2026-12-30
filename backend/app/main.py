from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic_settings import BaseSettings, SettingsConfigDict

from .schemas import CalculationRequest, CalculationResponse, HealthResponse


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "WeeklyByte API"
    app_version: str = "1.0.0"
    api_prefix: str = "/api/v1"
    cors_origins: list[str] = [
        "http://localhost:8080",
        "http://127.0.0.1:8080",
        "http://10.0.2.2:8000",
    ]


settings = Settings()

app = FastAPI(
    title=settings.app_name,
    version=settings.app_version,
    description="Backend API for WeeklyByte (RainWater Calculator).",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/", tags=["meta"])
def root() -> dict[str, str]:
    return {"message": f"{settings.app_name} is running", "docs": "/docs"}


@app.get("/health", response_model=HealthResponse, tags=["meta"])
def health_check() -> HealthResponse:
    return HealthResponse(status="ok", service=settings.app_name, version=settings.app_version)


@app.post(
    f"{settings.api_prefix}/calculate",
    response_model=CalculationResponse,
    tags=["calculator"],
)
def calculate_rainwater(payload: CalculationRequest) -> CalculationResponse:
    # 1 mm of rain on 1 m² equals 1 liter of water before runoff loss.
    liters = round(payload.roof_area_sqm * payload.rainfall_mm * payload.runoff_coefficient, 2)
    return CalculationResponse(
        harvestable_liters=liters,
        roof_area_sqm=payload.roof_area_sqm,
        rainfall_mm=payload.rainfall_mm,
        runoff_coefficient=payload.runoff_coefficient,
    )
