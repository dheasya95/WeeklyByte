from sqlalchemy import Boolean, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..core.database import Base


class Stall(Base):
    __tablename__ = "stalls"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    market_id: Mapped[int] = mapped_column(
        ForeignKey("markets.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    category_id: Mapped[int | None] = mapped_column(
        ForeignKey("categories.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    owner_id: Mapped[int | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    name: Mapped[str] = mapped_column(String(160), nullable=False)
    category: Mapped[str] = mapped_column(String(80), nullable=False)
    number: Mapped[str] = mapped_column(String(32), nullable=False)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    market: Mapped["Market"] = relationship(back_populates="stalls")  # type: ignore[name-defined]  # noqa: F821
    category_rel: Mapped["Category | None"] = relationship(back_populates="stalls")  # type: ignore[name-defined]  # noqa: F821
    owner: Mapped["User | None"] = relationship(back_populates="stalls")  # type: ignore[name-defined]  # noqa: F821
    products: Mapped[list["Product"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="stall",
        cascade="all, delete-orphan",
    )
    favorites: Mapped[list["Favorite"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="stall",
        cascade="all, delete-orphan",
    )
    feedback_items: Mapped[list["Feedback"]] = relationship(  # type: ignore[name-defined]  # noqa: F821
        back_populates="stall",
        cascade="all, delete-orphan",
    )
