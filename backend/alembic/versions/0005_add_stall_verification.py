"""Add verification_status, verification_note, and unique (market_id, number) on stalls

Revision ID: 0005_add_stall_verification
Revises: 0004_add_market_details
Create Date: 2026-12-30
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0005_add_stall_verification"
down_revision: str | None = "0004_add_market_details"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "stalls",
        sa.Column(
            "verification_status",
            sa.String(length=32),
            nullable=False,
            server_default="pending",
        ),
    )
    op.add_column("stalls", sa.Column("verification_note", sa.Text(), nullable=True))
    op.create_index("ix_stalls_number", "stalls", ["number"])
    op.create_index("ix_stalls_verification_status", "stalls", ["verification_status"])
    with op.batch_alter_table("stalls") as batch_op:
        batch_op.create_unique_constraint(
            "uq_stalls_market_number",
            ["market_id", "number"],
        )


def downgrade() -> None:
    with op.batch_alter_table("stalls") as batch_op:
        batch_op.drop_constraint("uq_stalls_market_number", type_="unique")
    op.drop_index("ix_stalls_verification_status", table_name="stalls")
    op.drop_index("ix_stalls_number", table_name="stalls")
    op.drop_column("stalls", "verification_note")
    op.drop_column("stalls", "verification_status")
