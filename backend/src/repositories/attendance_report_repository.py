
from models import AttendanceReport, Attendance, Student


def get_all(db):
    return db.query(AttendanceReport).all()


def get_by_id(db, record_id):
    return db.query(AttendanceReport).filter(
        AttendanceReport.report_id == record_id
    ).first()


def create(db, data):
    new_record = AttendanceReport(**data)
    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record


def update(db, record_id, data):
    record = get_by_id(db, record_id)

    if record is None:
        return None

    for key, value in data.items():
        if key != "report_id" and hasattr(record, key):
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


# Get attendance report for one lecture session
def get_session_report(db, session_id):
    return (
        db.query(Attendance, Student)
        .join(Student, Attendance.student_id == Student.student_id)
        .filter(Attendance.session_id == session_id)
        .order_by(Attendance.marked_at.asc())
        .all()
    )
