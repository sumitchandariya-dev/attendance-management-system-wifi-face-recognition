from repositories import attendance_report_repository, lecture_session_repository


def get_session_report(db, session_id):
    session = lecture_session_repository.get_by_id(db, session_id)
    if session is None:
        raise ValueError("Lecture session not found")

    records = attendance_report_repository.get_session_report(db, session_id)
    attendance = []
    for record, student in records:
        attendance.append({
            "attendance_id": record.attendance_id,
            "student_id": student.student_id,
            "enrollment_no": student.enrollment_no,
            "student_name": f"{student.fname} {student.lname}".strip(),
            "marked_at": record.marked_at,
            "status": record.status,
            "wifi_verified": record.wifi_verified,
            "face_verified": record.face_verified,
        })

    return {
        "session_id": session.session_id,
        "total_marked": len(attendance),
        "attendance": attendance,
    }
