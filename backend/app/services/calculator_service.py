from ..schemas.calculator import CalculationRequest, CalculationResponse


def calculate_rainwater(payload: CalculationRequest) -> CalculationResponse:
    # 1 mm of rain on 1 m² equals 1 liter of water before runoff loss.
    liters = round(
        payload.roof_area_sqm * payload.rainfall_mm * payload.runoff_coefficient,
        2,
    )
    return CalculationResponse(
        harvestable_liters=liters,
        roof_area_sqm=payload.roof_area_sqm,
        rainfall_mm=payload.rainfall_mm,
        runoff_coefficient=payload.runoff_coefficient,
    )
