"""Idempotent seed script for clearly labelled demonstration data.

WARNING: Every record created here is fictional placeholder data for development
and UI previews only. Do NOT present these records as verified real-world data.
"""

from decimal import Decimal

from sqlalchemy.orm import Session

from ..core.database import Base, SessionLocal, engine
from ..models import Announcement, Category, Market, Product, Stall

DEMO_NOTICE = (
    "DEMO DATA ONLY — Fictional sample markets, shops, stall numbers, "
    "categories, and products for testing. Not verified real-world information."
)

DEMO_CATEGORIES = [
    {
        "name": "[DEMO] Fresh Produce",
        "slug": "demo-fresh-produce",
        "description": "Demonstration category for sample fruits and vegetables.",
    },
    {
        "name": "[DEMO] Bakery & Grains",
        "slug": "demo-bakery-grains",
        "description": "Demonstration category for sample breads and baked goods.",
    },
    {
        "name": "[DEMO] Pantry & Spices",
        "slug": "demo-pantry-spices",
        "description": "Demonstration category for sample jars, honey, and spices.",
    },
    {
        "name": "[DEMO] Street Food",
        "slug": "demo-street-food",
        "description": "Demonstration category for sample prepared food stalls.",
    },
    {
        "name": "[DEMO] Handicrafts",
        "slug": "demo-handicrafts",
        "description": "Demonstration category for sample handmade goods.",
    },
]

DEMO_MARKETS = [
    {
        "name": "[DEMO] Central Sunday Market",
        "location": "Sample Downtown Square (Demo Location)",
        "day_of_week": "Sunday",
        "stall_count": 3,
        "is_open": True,
    },
    {
        "name": "[DEMO] Greenfield Farmers Market",
        "location": "Sample East Park Avenue (Demo Location)",
        "day_of_week": "Wednesday",
        "stall_count": 2,
        "is_open": True,
    },
    {
        "name": "[DEMO] Harbor Night Market",
        "location": "Sample Pier 4 Promenade (Demo Location)",
        "day_of_week": "Friday",
        "stall_count": 1,
        "is_open": False,
    },
]

DEMO_STALLS = [
    {
        "market_name": "[DEMO] Central Sunday Market",
        "category_slug": "demo-fresh-produce",
        "name": "[DEMO] Harvest Greens Shop",
        "category": "[DEMO] Fresh Produce",
        "number": "DEMO-A01",
        "description": "Sample produce stall (demonstration data only).",
    },
    {
        "market_name": "[DEMO] Central Sunday Market",
        "category_slug": "demo-bakery-grains",
        "name": "[DEMO] Hearth & Grain Bakery",
        "category": "[DEMO] Bakery & Grains",
        "number": "DEMO-A02",
        "description": "Sample bakery stall (demonstration data only).",
    },
    {
        "market_name": "[DEMO] Central Sunday Market",
        "category_slug": "demo-handicrafts",
        "name": "[DEMO] Loom & Craft Studio",
        "category": "[DEMO] Handicrafts",
        "number": "DEMO-B01",
        "description": "Sample handicrafts shop (demonstration data only).",
    },
    {
        "market_name": "[DEMO] Greenfield Farmers Market",
        "category_slug": "demo-pantry-spices",
        "name": "[DEMO] Valley Pantry Co.",
        "category": "[DEMO] Pantry & Spices",
        "number": "DEMO-C01",
        "description": "Sample pantry shop (demonstration data only).",
    },
    {
        "market_name": "[DEMO] Greenfield Farmers Market",
        "category_slug": "demo-fresh-produce",
        "name": "[DEMO] Orchard Basket Stall",
        "category": "[DEMO] Fresh Produce",
        "number": "DEMO-C02",
        "description": "Sample fruit stall (demonstration data only).",
    },
    {
        "market_name": "[DEMO] Harbor Night Market",
        "category_slug": "demo-street-food",
        "name": "[DEMO] Spice Route Kitchen",
        "category": "[DEMO] Street Food",
        "number": "DEMO-D01",
        "description": "Sample food stall (demonstration data only).",
    },
]

DEMO_PRODUCTS = [
    {
        "stall_number": "DEMO-A01",
        "category_slug": "demo-fresh-produce",
        "name": "[DEMO] Seasonal Greens Basket",
        "description": "Illustrative sample product — not a real listing or price.",
        "price": Decimal("4.50"),
        "unit": "basket",
    },
    {
        "stall_number": "DEMO-A01",
        "category_slug": "demo-fresh-produce",
        "name": "[DEMO] Heirloom Tomato Pack",
        "description": "Illustrative sample product — not a real listing or price.",
        "price": Decimal("3.25"),
        "unit": "500g",
    },
    {
        "stall_number": "DEMO-A02",
        "category_slug": "demo-bakery-grains",
        "name": "[DEMO] Country Sourdough Loaf",
        "description": "Illustrative sample product — not a real listing or price.",
        "price": Decimal("5.00"),
        "unit": "loaf",
    },
    {
        "stall_number": "DEMO-B01",
        "category_slug": "demo-handicrafts",
        "name": "[DEMO] Woven Canvas Tote",
        "description": "Illustrative sample product — not a real listing or price.",
        "price": Decimal("12.00"),
        "unit": "piece",
    },
    {
        "stall_number": "DEMO-C01",
        "category_slug": "demo-pantry-spices",
        "name": "[DEMO] Sample Honey Jar",
        "description": "Illustrative sample product — not a real listing or price.",
        "price": Decimal("6.75"),
        "unit": "250g jar",
    },
    {
        "stall_number": "DEMO-D01",
        "category_slug": "demo-street-food",
        "name": "[DEMO] Street Spice Wrap",
        "description": "Illustrative sample product — not a real listing or price.",
        "price": Decimal("7.50"),
        "unit": "serving",
    },
]


def seed_demo_data(db: Session) -> dict[str, int]:
    """Insert clearly labelled demonstration records idempotently."""
    counts = {
        "categories": 0,
        "markets": 0,
        "stalls": 0,
        "products": 0,
        "announcements": 0,
    }

    categories_by_slug: dict[str, Category] = {}
    for entry in DEMO_CATEGORIES:
        category = db.query(Category).filter(Category.slug == entry["slug"]).first()
        if category is None:
            category = Category(**entry)
            db.add(category)
            db.flush()
            counts["categories"] += 1
        categories_by_slug[entry["slug"]] = category

    markets_by_name: dict[str, Market] = {}
    for entry in DEMO_MARKETS:
        market = db.query(Market).filter(Market.name == entry["name"]).first()
        if market is None:
            market = Market(**entry)
            db.add(market)
            db.flush()
            counts["markets"] += 1
        markets_by_name[entry["name"]] = market

    stalls_by_number: dict[str, Stall] = {}
    for entry in DEMO_STALLS:
        stall = db.query(Stall).filter(Stall.number == entry["number"]).first()
        if stall is None:
            market = markets_by_name[entry["market_name"]]
            category = categories_by_slug[entry["category_slug"]]
            stall = Stall(
                market_id=market.id,
                category_id=category.id,
                name=entry["name"],
                category=entry["category"],
                number=entry["number"],
                description=entry["description"],
                is_active=True,
            )
            db.add(stall)
            db.flush()
            counts["stalls"] += 1
        stalls_by_number[entry["number"]] = stall

    for entry in DEMO_PRODUCTS:
        stall = stalls_by_number[entry["stall_number"]]
        product = (
            db.query(Product)
            .filter(Product.stall_id == stall.id, Product.name == entry["name"])
            .first()
        )
        if product is None:
            category = categories_by_slug[entry["category_slug"]]
            product = Product(
                stall_id=stall.id,
                category_id=category.id,
                name=entry["name"],
                description=entry["description"],
                price=entry["price"],
                unit=entry["unit"],
                is_available=True,
            )
            db.add(product)
            counts["products"] += 1

    title = "[DEMO] Demonstration Data Notice"
    existing_notice = (
        db.query(Announcement).filter(Announcement.title == title).first()
    )
    if existing_notice is None:
        db.add(
            Announcement(
                market_id=None,
                author_id=None,
                title=title,
                body=DEMO_NOTICE,
                is_active=True,
            )
        )
        counts["announcements"] += 1

    db.commit()
    return counts


def main() -> None:
    Base.metadata.create_all(bind=engine)
    with SessionLocal() as db:
        inserted = seed_demo_data(db)
    print(f"Seeded demonstration records: {inserted}")
    print(DEMO_NOTICE)


if __name__ == "__main__":
    main()
