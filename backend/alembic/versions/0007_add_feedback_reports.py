"""Add feedback_type, status, report fields, and nullable rating on feedback table

Revision ID: 0007_add_feedback_reports
Revises: 0006_add_recently_viewed
Create Date: 2026-12-30
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

revision: str = "0007_add_feedback_reports"
down_revision: str | None = "0006_add_recently_viewed"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    with op.batch_alter_table("feedback") as batch_op:
        batch_op.drop_constraint("ck_feedback_rating_range", type_="check")
        batch_op.alter_column("rating", existing_type=sa.Integer(), nullable=True)
        batch_op.add_column(
            sa.Column(
                "feedback_type",
                sa.String(length=40),
                nullable=False,
                server_default="general_feedback",
            )
        )
        batch_op.add_column(
            sa.Column(
                "status",
                sa.String(length=32),
                nullable=False,
                server_default="open",
            )
        )
        batch_op.add_column(
            sa.Column("reported_shop_name", sa.String(length=160), nullable=True)
        )
        batch_op.add_column(
            sa.Column("reported_stall_number", sa.String(length=32), nullable=True)
        )
        batch_op.add_column(sa.Column("resolution_note", sa.Text(), nullable=True))
        batch_op.create_check_constraint(
            "ck_feedback_rating_range",
            "rating IS NULL OR (rating >= 1 AND rating <= 5)",
        )
    op.create_index("ix_feedback_feedback_type", "feedback", ["feedback_type"])
    op.create_index("ix_feedback_status", "feedback", ["status"])


def downgrade() -> None:
    op.drop_index("ix_feedback_status", table_name="feedback")
    op.drop_index("ix_feedback_feedback_type", table_name="feedback")
    with op.batch_alter_table("feedback") as batch_op:
        batch_op.drop_constraint("ck_feedback_rating_range", type_="check")
        batch_op.drop_column("resolution_note")
        batch_op.drop_column("reported_stall_number")
        batch_op.drop_column("reported_shop_name")
        batch_op.drop_column("status")
        batch_op.drop_column("feedback_type")
        batch_op.alter_column("rating", existing_type=sa.Integer(), nullable=False)
        batch_op.create_check_constraint(
            "ck_feedback_rating_range",
            "rating >= 1 AND rating <= 5",
        )
