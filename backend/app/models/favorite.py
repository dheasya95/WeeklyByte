from datetime import UTC, datetime

from sqlalchemy import DateTime, ForeignKey, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class Favorite(Base):
    __tablename__ = "favorites"
    __table_args__ = (
        UniqueConstraint("user_id", "market_id", name="uq_favorites_user_market"),
        UniqueConstraint("user_id", "stall_id", name="uq_favorites_user_stall"),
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
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(UTC),
        nullable=False,
    )

    user: Mapped["User"] = relationship(back_populates="favorites")  # type: ignore[name-defined]  # noqa: F821
    market: Mapped["Market | None"] = relationship(back_populates="favorites")  # type: ignore[name-defined]  # noqa: F821
    stall: Mapped["Stall | None"] = relationship(back_populates="favorites")  # type: ignore[name-defined]  # noqa: F821
