from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base
from app.db.seed_demo import seed_demo_data
from app.models import Announcement, Category, Market, Product, Stall


def test_seed_demo_data_is_idempotent_and_labelled() -> None:
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)
    SessionLocal = sessionmaker(bind=engine)

    with SessionLocal() as db:
        first_run = seed_demo_data(db)
        assert first_run["categories"] == 5
        assert first_run["markets"] == 3
        assert first_run["stalls"] == 6
        assert first_run["products"] == 6
        assert first_run["announcements"] == 1

        second_run = seed_demo_data(db)
        assert all(count == 0 for count in second_run.values())

        for category in db.query(Category).all():
            assert "[DEMO]" in category.name
        for market in db.query(Market).all():
            assert "[DEMO]" in market.name
        for stall in db.query(Stall).all():
            assert "[DEMO]" in stall.name
            assert stall.number.startswith("DEMO-")
        for product in db.query(Product).all():
            assert "[DEMO]" in product.name
        for announcement in db.query(Announcement).all():
            assert "[DEMO]" in announcement.title
            assert "Not verified" in announcement.body
    engine.dispose()
