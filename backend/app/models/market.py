from sqlalchemy import Boolean, Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class Market(Base):
    __tablename__ = "markets"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String(160), nullable=False, index=True)
    location: Mapped[str] = mapped_column(String(255), nullable=False)
    day_of_week: Mapped[str] = mapped_column(String(32), nullable=False)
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
