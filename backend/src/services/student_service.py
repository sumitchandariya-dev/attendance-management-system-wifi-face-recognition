"""Service functions for Student.

Creating a student profile does not enroll their face. Face enrollment is
performed later through the dedicated face-verification endpoint.
"""

from repositories import student_repository


# ---------------- EXISTING CRUD FUNCTIONS ----------------

def get_all_records(db):
    return student_repository.get_all(db)


def get_record_by_id(db, record_id):
    return student_repository.get_by_id(db, record_id)


def create_record(db, data):
    return student_repository.create(db, data)


def update_record(db, record_id, data):
    return student_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return student_repository.delete(db, record_id)


# ---------------- STUDENT PROFILE REGISTRATION ----------------

def register_student_with_face(db, data, image_bytes=None):
    """Backward-compatible function name; creates a profile without a face."""
    data.pop("face_encoding", None)
    data.pop("face_registered", None)

    student = student_repository.create_pending(db, data)
    student.face_encoding = None
    student.face_registered = False

    db.commit()
    db.refresh(student)
    return student
