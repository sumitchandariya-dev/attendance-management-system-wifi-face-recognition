
"""
Repository functions for the Student model.
"""

from models import Student


def get_all(db):
    return db.query(Student).all()


def get_by_id(db, record_id):
    return db.query(Student).filter(
        Student.student_id == record_id
    ).first()


def create(db, data):
    """Existing CRUD create function."""
    new_record = Student(**data)
    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record


def create_pending(db, data):
    """
    Add student without committing.
    Allows student and face data to be saved together.
    """
    new_record = Student(**data)
    db.add(new_record)
    db.flush()
    return new_record


def update(db, record_id, data):
    record = get_by_id(db, record_id)

    if record is None:
        return None

    for key, value in data.items():
        if key != "student_id" and hasattr(record, key):
            setattr(record, key, value)

    db.commit()
    db.refresh(record)
    return record


def delete(db, record_id):
    record = get_by_id(db, record_id)

    if record is None:
        return False

    db.delete(record)
    db.commit()
    return True
