from datetime import UTC, datetime
from enum import StrEnum

from sqlalchemy import CheckConstraint, DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class FeedbackType(StrEnum):
    GENERAL_FEEDBACK = "general_feedback"
    INCORRECT_STALL_REPORT = "incorrect_stall_report"
    MISSING_SHOP_REPORT = "missing_shop_report"


class FeedbackStatus(StrEnum):
    OPEN = "open"
    IN_REVIEW = "in_review"
    RESOLVED = "resolved"
    DISMISSED = "dismissed"


class Feedback(Base):
    __tablename__ = "feedback"
    __table_args__ = (
        CheckConstraint(
            "rating IS NULL OR (rating >= 1 AND rating <= 5)",
            name="ck_feedback_rating_range",
        ),
    )

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    market_id: Mapped[int | None] = mapped_column(
        ForeignKey("markets.id", ondelete="CASCADE"),
        nullable=True,
        index=True,
    )
    stall_id: Mapped[int | None] = mapped_column(
        ForeignKey("stalls.id", ondelete="CASCADE"),
        nullable=True,
        index=True,
    )
    feedback_type: Mapped[str] = mapped_column(
        String(40),
        default=FeedbackType.GENERAL_FEEDBACK.value,
        server_default=FeedbackType.GENERAL_FEEDBACK.value,
        nullable=False,
        index=True,
    )
    status: Mapped[str] = mapped_column(
        String(32),
        default=FeedbackStatus.OPEN.value,
        server_default=FeedbackStatus.OPEN.value,
        nullable=False,
        index=True,
    )
    rating: Mapped[int | None] = mapped_column(Integer, nullable=True)
    comment: Mapped[str | None] = mapped_column(Text, nullable=True)
    reported_shop_name: Mapped[str | None] = mapped_column(String(160), nullable=True)
    reported_stall_number: Mapped[str | None] = mapped_column(String(32), nullable=True)
    resolution_note: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(UTC),
        nullable=False,
    )

    user: Mapped["User"] = relationship(back_populates="feedback_items")  # type: ignore[name-defined]  # noqa: F821
    market: Mapped["Market | None"] = relationship(back_populates="feedback_items")  # type: ignore[name-defined]  # noqa: F821
    stall: Mapped["Stall | None"] = relationship(back_populates="feedback_items")  # type: ignore[name-defined]  # noqa: F821
