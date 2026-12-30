from sqlalchemy import Boolean, Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class Market(Base):
    __tablename__ = "markets"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String(160), nullable=False, index=True)
    location: Mapped[str] = mapped_column(String(255), nullable=False)
    address: Mapped[str | None] = mapped_column(String(255), nullable=True)
    city: Mapped[str | None] = mapped_column(String(120), nullable=True, index=True)
    state: Mapped[str | None] = mapped_column(String(120), nullable=True)
    postal_code: Mapped[str | None] = mapped_column(String(32), nullable=True)
    day_of_week: Mapped[str] = mapped_column(String(32), nullable=False)
    operating_days: Mapped[str | None] = mapped_column(String(160), nullable=True)
    opening_time: Mapped[str | None] = mapped_column(String(16), nullable=True)
    closing_time: Mapped[str | None] = mapped_column(String(16), nullable=True)
    stall_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_open: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    stalls: Mapped[list["Stall"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="market",
        cascade="all, delete-orphan",
    )
    favorites: Mapped[list["Favorite"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="market",
        cascade="all, delete-orphan",
    )
    feedback_items: Mapped[list["Feedback"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="market",
        cascade="all, delete-orphan",
    )
    announcements: Mapped[list["Announcement"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="market",
        cascade="all, delete-orphan",
    )
    recently_viewed_items: Mapped[list["RecentlyViewed"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="market",
        cascade="all, delete-orphan",
    )
