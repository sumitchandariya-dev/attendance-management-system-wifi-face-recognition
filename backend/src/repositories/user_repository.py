
"""
Repository functions for the User model.
"""

from models import User, Student


def get_all(db):
    return db.query(User).all()


def get_by_id(db, record_id):
    return db.query(User).filter(
        User.user_id == record_id
    ).first()


def get_by_username(db, username):
    return db.query(User).filter(
        User.username == username
    ).first()


def get_student_by_user_id(db, user_id):
    return db.query(Student).filter(
        Student.user_id == user_id
    ).first()


def update_password(db, user_id, new_password):
    user = get_by_id(db, user_id)

    if user is None:
        return None

    user.password = new_password
    db.commit()
    db.refresh(user)

    return user


def create(db, data):
    new_record = User(**data)
    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record


def update(db, record_id, data):
    record = get_by_id(db, record_id)

    if record is None:
        return None

    for key, value in data.items():
        if key != "user_id" and hasattr(record, key):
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
