"""Add recently_viewed table for user browsing history

Revision ID: 0006_add_recently_viewed
Revises: 0005_add_stall_verification
Create Date: 2026-12-30
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0006_add_recently_viewed"
down_revision: str | None = "0005_add_stall_verification"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "recently_viewed",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("market_id", sa.Integer(), sa.ForeignKey("markets.id", ondelete="CASCADE"), nullable=True),
        sa.Column("stall_id", sa.Integer(), sa.ForeignKey("stalls.id", ondelete="CASCADE"), nullable=True),
        sa.Column("view_count", sa.Integer(), nullable=False, server_default="1"),
        sa.Column("viewed_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("user_id", "market_id", name="uq_recently_viewed_user_market"),
        sa.UniqueConstraint("user_id", "stall_id", name="uq_recently_viewed_user_stall"),
    )
    op.create_index("ix_recently_viewed_id", "recently_viewed", ["id"])
    op.create_index("ix_recently_viewed_user_id", "recently_viewed", ["user_id"])
    op.create_index("ix_recently_viewed_market_id", "recently_viewed", ["market_id"])
    op.create_index("ix_recently_viewed_stall_id", "recently_viewed", ["stall_id"])
    op.create_index("ix_recently_viewed_viewed_at", "recently_viewed", ["viewed_at"])


def downgrade() -> None:
    op.drop_table("recently_viewed")
