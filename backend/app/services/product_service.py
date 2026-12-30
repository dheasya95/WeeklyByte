from decimal import Decimal

from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session

from ..models.category import Category
from ..models.product import Product
from ..models.stall import Stall
from ..models.user import User, UserRole
from ..schemas.product import ProductCreate, ProductPriceUpdate, ProductUpdate


def list_products(
    db: Session,
    *,
    stall_id: int | None = None,
    market_id: int | None = None,
    category_id: int | None = None,
    query: str | None = None,
    min_price: Decimal | None = None,
    max_price: Decimal | None = None,
    is_available: bool | None = None,
    limit: int = 50,
    offset: int = 0,
) -> list[Product]:
    stmt = db.query(Product)
    if market_id is not None:
        stmt = stmt.join(Stall, Product.stall_id == Stall.id).filter(
            Stall.market_id == market_id
        )
    if stall_id is not None:
        stmt = stmt.filter(Product.stall_id == stall_id)
    if category_id is not None:
        stmt = stmt.filter(Product.category_id == category_id)
    if is_available is not None:
        stmt = stmt.filter(Product.is_available == is_available)
    if min_price is not None:
        stmt = stmt.filter(Product.price >= min_price)
    if max_price is not None:
        stmt = stmt.filter(Product.price <= max_price)
    if query:
        pattern = f"%{query.strip()}%"
        stmt = stmt.filter(
            or_(
                Product.name.ilike(pattern),
                Product.description.ilike(pattern),
                Product.unit.ilike(pattern),
            )
        )
    return stmt.order_by(Product.id.asc()).offset(offset).limit(limit).all()


def get_product_or_404(db: Session, product_id: int) -> Product:
    product = db.query(Product).filter(Product.id == product_id).first()
    if product is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found",
        )
    return product


def _ensure_category_exists(db: Session, category_id: int | None) -> None:
    if category_id is None:
        return
    if db.query(Category).filter(Category.id == category_id).first() is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Category not found",
        )


def _ensure_stall_access(db: Session, stall_id: int, actor: User) -> Stall:
    stall = db.query(Stall).filter(Stall.id == stall_id).first()
    if stall is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Stall not found",
        )
    if actor.role != UserRole.ADMINISTRATOR.value and stall.owner_id != actor.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only the stall owner or an administrator can manage products for this stall",
        )
    return stall


def create_product(db: Session, payload: ProductCreate, actor: User) -> Product:
    _ensure_stall_access(db, payload.stall_id, actor)
    _ensure_category_exists(db, payload.category_id)
    product = Product(**payload.model_dump())
    db.add(product)
    db.commit()
    db.refresh(product)
    return product


def update_product(
    db: Session,
    product_id: int,
    payload: ProductUpdate,
    actor: User,
) -> Product:
    product = get_product_or_404(db, product_id)
    _ensure_stall_access(db, product.stall_id, actor)
    updates = payload.model_dump(exclude_unset=True)
    if "category_id" in updates:
        _ensure_category_exists(db, updates["category_id"])
    for field, value in updates.items():
        setattr(product, field, value)
    db.commit()
    db.refresh(product)
    return product


def update_product_price(
    db: Session,
    product_id: int,
    payload: ProductPriceUpdate,
    actor: User,
) -> Product:
    product = get_product_or_404(db, product_id)
    _ensure_stall_access(db, product.stall_id, actor)
    product.price = payload.price
    if payload.unit is not None:
        product.unit = payload.unit
    db.commit()
    db.refresh(product)
    return product


def update_product_availability(
    db: Session,
    product_id: int,
    is_available: bool,
    actor: User,
) -> Product:
    product = get_product_or_404(db, product_id)
    _ensure_stall_access(db, product.stall_id, actor)
    product.is_available = is_available
    db.commit()
    db.refresh(product)
    return product


def delete_product(db: Session, product_id: int, actor: User) -> None:
    product = get_product_or_404(db, product_id)
    _ensure_stall_access(db, product.stall_id, actor)
    db.delete(product)
    db.commit()
