
"""
Repository functions for FaceVerification.
"""

from models import FaceVerification, WifiVerification


def get_all(db):
    return db.query(FaceVerification).all()


def get_by_id(db, record_id):
    return db.query(FaceVerification).filter(
        FaceVerification.face_verification_id == record_id
    ).first()


def create(db, data):
    new_record = FaceVerification(**data)
    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record


def update(db, record_id, data):
    record = get_by_id(db, record_id)

    if record is None:
        return None

    for key, value in data.items():
        if key != "face_verification_id" and hasattr(record, key):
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


def has_successful_wifi(db, student_id, session_id):

    latest_verification = db.query(WifiVerification).filter(
        WifiVerification.student_id == student_id,
        WifiVerification.session_id == session_id
    ).order_by(
        WifiVerification.verified_at.desc()
    ).first()

    return (
        latest_verification is not None
        and latest_verification.result == "SUCCESS"
    )
