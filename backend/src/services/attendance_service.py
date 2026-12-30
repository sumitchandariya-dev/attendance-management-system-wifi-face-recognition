
"""
Attendance application logic.
"""
from datetime import datetime
from models import (
    LectureSession,
    Subject,
    WifiVerification,
    FaceVerification
)

from services.session_utils import require_active_session

from repositories import (
    attendance_repository,
    lecture_session_repository,
    student_repository
)


# ---------------- CRUD FUNCTIONS ----------------

def get_all_records(db):
    return attendance_repository.get_all(db)


def get_record_by_id(db, attendance_id):
    return attendance_repository.get_by_id(db, attendance_id)


def create_record(db, data):
    return attendance_repository.create(db, data)


def update_record(db, attendance_id, data):
    return attendance_repository.update(db, attendance_id, data)


def delete_record(db, attendance_id):
    return attendance_repository.delete(db, attendance_id)


# ---------------- MARK ATTENDANCE ----------------

def mark_attendance(db, session_id, student_id):

    # 1. Check lecture session
    session = lecture_session_repository.get_by_id(db, session_id)

    if session is None:
        raise ValueError("Lecture session not found.")

    require_active_session(db, session)

    # 2. Check student
    student = student_repository.get_by_id(db, student_id)

    if student is None:
        raise ValueError("Student not found.")

    # 3. Check subject eligibility
    subject = db.query(Subject).filter(
        Subject.subject_id == session.subject_id
    ).first()

    if subject is None:
        raise ValueError("Subject not found.")

    if (
        student.course_id != subject.course_id
        or student.semester != subject.semester
    ):
        raise ValueError("Student is not eligible for this subject.")

   
    # 4. Check latest Wi-Fi verification
    wifi_record = db.query(WifiVerification).filter(
        WifiVerification.student_id == student_id,
        WifiVerification.session_id == session_id
    ).order_by(
        WifiVerification.verified_at.desc()
    ).first()

    if wifi_record is None or wifi_record.result != "SUCCESS":
        raise ValueError(
            "Please complete successful Wi-Fi verification first."
        )

    # 5. Check latest Face verification
    face_record = db.query(FaceVerification).filter(
        FaceVerification.student_id == student_id,
        FaceVerification.session_id == session_id
    ).order_by(
        FaceVerification.verified_at.desc()
    ).first()

    if face_record is None or face_record.result != "SUCCESS":
        raise ValueError(
            "Please complete successful face verification first."
        )


    # 6. Prevent duplicate attendance
    from models import Attendance
    existing = db.query(Attendance).filter(
        Attendance.session_id == session_id,
        Attendance.student_id == student_id
    ).first()
    if existing:
        raise ValueError("Attendance has already been marked.")

    # 7. Prepare attendance record
    attendance_data = {
    "session_id": session_id,
    "teacher_id": session.teacher_id,
    "classroom_id": session.classroom_id,
    "student_id": student_id,
    "marked_at": datetime.now(),
    "status": "PRESENT",
    "wifi_verified": True,
    "face_verified": True
}

    # 8. Save attendance
    return attendance_repository.create(db, attendance_data)
