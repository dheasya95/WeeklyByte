from pydantic import BaseModel, Field


class AdminOverviewResponse(BaseModel):
    total_users: int
    customers: int
    shopkeepers: int
    administrators: int
    total_markets: int
    total_stalls: int
    pending_stalls: int
    verified_stalls: int
    rejected_stalls: int
    total_products: int
    open_reports: int


class AdminUserStatusUpdate(BaseModel):
    is_active: bool


class AdminApprovalAction(BaseModel):
    note: str | None = Field(default=None, max_length=500)
