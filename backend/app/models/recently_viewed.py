from datetime import UTC, datetime

from sqlalchemy import DateTime, ForeignKey, Integer, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class RecentlyViewed(Base):
    """Persisted browsing history record for a user viewing a market or stall."""

    __tablename__ = "recently_viewed"
    __table_args__ = (
        UniqueConstraint("user_id", "market_id", name="uq_recently_viewed_user_market"),
        UniqueConstraint("user_id", "stall_id", name="uq_recently_viewed_user_stall"),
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
    view_count: Mapped[int] = mapped_column(
        Integer,
        default=1,
        server_default="1",
        nullable=False,
    )
    viewed_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(UTC),
        nullable=False,
        index=True,
    )

    user: Mapped["User"] = relationship(back_populates="recently_viewed_items")  # type: ignore[name-defined]  # noqa: F821
    market: Mapped["Market | None"] = relationship(back_populates="recently_viewed_items")  # type: ignore[name-defined]  # noqa: F821
    stall: Mapped["Stall | None"] = relationship(back_populates="recently_viewed_items")  # type: ignore[name-defined]  # noqa: F821
