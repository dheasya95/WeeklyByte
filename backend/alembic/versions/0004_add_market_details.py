"""Add address, city, state, postal_code, operating_days, opening_time, closing_time to markets

Revision ID: 0004_add_market_details
Revises: 0003_add_user_profile_fields
Create Date: 2026-12-30
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0004_add_market_details"
down_revision: str | None = "0003_add_user_profile_fields"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("markets", sa.Column("address", sa.String(length=255), nullable=True))
    op.add_column("markets", sa.Column("city", sa.String(length=120), nullable=True))
    op.add_column("markets", sa.Column("state", sa.String(length=120), nullable=True))
    op.add_column("markets", sa.Column("postal_code", sa.String(length=32), nullable=True))
    op.add_column("markets", sa.Column("operating_days", sa.String(length=160), nullable=True))
    op.add_column("markets", sa.Column("opening_time", sa.String(length=16), nullable=True))
    op.add_column("markets", sa.Column("closing_time", sa.String(length=16), nullable=True))
    op.create_index("ix_markets_city", "markets", ["city"])


def downgrade() -> None:
    op.drop_index("ix_markets_city", table_name="markets")
    op.drop_column("markets", "closing_time")
    op.drop_column("markets", "opening_time")
    op.drop_column("markets", "operating_days")
    op.drop_column("markets", "postal_code")
    op.drop_column("markets", "state")
    op.drop_column("markets", "city")
    op.drop_column("markets", "address")
