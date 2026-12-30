"""
Repository functions for the Classroom model.

Each function receives a SQLAlchemy database session (db).
The data argument for create() and update() must be a dictionary
whose keys match columns/attributes in the Classroom model.
"""

from models import Classroom


def get_all(db):
    """Return all Classroom records."""
    return db.query(Classroom).all()


def get_by_id(db, record_id):
    """Return one Classroom record by its primary key, or None."""
    return db.query(Classroom).filter(Classroom.classroom_id == record_id).first()


def create(db, data):
    """Create and return a new Classroom record."""
    new_record = Classroom(**data)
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
        if key != "classroom_id" and hasattr(record, key):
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


def update_wifi_for_all_classrooms(db, wifi_ssid):

    updated_count = db.query(Classroom).update(
        {Classroom.authorized_wifi_ssid: wifi_ssid},
        synchronize_session=False
    )

    if updated_count == 0:
        raise ValueError("No classrooms found")

    db.commit()

    return updated_count