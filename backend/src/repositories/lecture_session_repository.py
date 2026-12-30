
from models import LectureSession


def get_all(db):
    return db.query(LectureSession).all()


def get_by_id(db, record_id):
    return db.query(LectureSession).filter(
        LectureSession.session_id == record_id
    ).first()


def create(db, data):
    new_record = LectureSession(**data)
    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record


def update(db, record_id, data):
    record = get_by_id(db, record_id)

    if record is None:
        return None

    for key, value in data.items():
        if key != "session_id" and hasattr(record, key):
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


def get_active_sessions(db):
    return db.query(LectureSession).filter(
        LectureSession.status == "ACTIVE"
    ).all()
