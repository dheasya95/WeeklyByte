from pydantic import BaseModel, ConfigDict, Field


class StallCreate(BaseModel):
    market_id: int
    name: str = Field(..., min_length=1, max_length=160)
    category: str = Field(..., min_length=1, max_length=80)
    number: str = Field(..., min_length=1, max_length=32)


class StallResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    market_id: int
    name: str
    category: str
    number: str
