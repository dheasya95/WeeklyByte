from pydantic import BaseModel, Field


class HealthResponse(BaseModel):
    status: str = "ok"
    service: str = "WeeklyByte API"
    version: str = "1.0.0"
    environment: str = "development"


class CalculationRequest(BaseModel):
    roof_area_sqm: float = Field(..., gt=0, description="Catchment roof area in square meters")
    rainfall_mm: float = Field(..., ge=0, description="Annual or period rainfall in millimeters")
    runoff_coefficient: float = Field(
        default=0.85,
        gt=0,
        le=1.0,
        description="Roof runoff coefficient (e.g., 0.85 for metal/concrete)",
    )


class CalculationResponse(BaseModel):
    harvestable_liters: float
    roof_area_sqm: float
    rainfall_mm: float
    runoff_coefficient: float
