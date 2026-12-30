"""
Repository functions for the WifiVerification model.

Each function receives a SQLAlchemy database session (db).
The data argument for create() and update() must be a dictionary
whose keys match columns/attributes in the WifiVerification model.
"""

from models import WifiVerification
from models import WifiSetting


def get_all(db):
    """Return all WifiVerification records."""
    return db.query(WifiVerification).all()


def get_by_id(db, record_id):
    """Return one WifiVerification record by its primary key, or None."""
    return db.query(WifiVerification).filter(WifiVerification.wifi_verification_id == record_id).first()


def create(db, data):
    """Create and return a new WifiVerification record."""
    new_record = WifiVerification(**data)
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
        if key != "wifi_verification_id" and hasattr(record, key):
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


def get_authorized_wifi_settings(db):
    """Get the global authorized college Wi-Fi settings."""

    return db.query(WifiSetting).filter(
        WifiSetting.settings_id == 1
    ).first()
