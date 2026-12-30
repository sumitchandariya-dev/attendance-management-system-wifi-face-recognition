"""
Repository functions for the UserRole model.

Each function receives a SQLAlchemy database session (db).
The data argument for create() and update() must be a dictionary
whose keys match columns/attributes in the UserRole model.
"""

from models import UserRole


def get_all(db):
    """Return all UserRole records."""
    return db.query(UserRole).all()


def get_by_id(db, record_id):
    """Return one UserRole record by its primary key, or None."""
    return db.query(UserRole).filter(UserRole.role_id == record_id).first()


def create(db, data):
    """Create and return a new UserRole record."""
    new_record = UserRole(**data)
    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record


def update(db, record_id, data):
    """Update a record by primary key. Return None if it does not exist."""
    record = get_by_id(db, record_id)

    if record is None:
        return None

    for key, value in data.items():
        # Do not allow changing the primary key through this function.
        if key != "role_id" and hasattr(record, key):
            setattr(record, key, value)

    db.commit()
    db.refresh(record)
    return record


def delete(db, record_id):
    """Delete a record by primary key. Return True if deleted, otherwise False."""
    record = get_by_id(db, record_id)

    if record is None:
        return False

    db.delete(record)
    db.commit()
    return True
