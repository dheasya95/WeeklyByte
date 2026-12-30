from fastapi import APIRouter

from ..schemas.calculator import CalculationRequest, CalculationResponse
from ..services import calculator_service

router = APIRouter(tags=["calculator"])


@router.post("/calculate", response_model=CalculationResponse)
def calculate_rainwater(payload: CalculationRequest) -> CalculationResponse:
    return calculator_service.calculate_rainwater(payload)
