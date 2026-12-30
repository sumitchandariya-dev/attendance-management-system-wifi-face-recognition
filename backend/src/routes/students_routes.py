
"""Student administration and student self-registration routes.

Admin-created and self-registered students receive a new users row and a
linked students row. Face registration is a separate operation.
"""

import json

from fastapi import APIRouter, Depends, HTTPException, Body, Form
from sqlalchemy.orm import Session
from pwdlib import PasswordHash

from database import get_db
from dependencies.auth_dependency import get_current_admin, get_current_student
from models import User, Student, Department, Course

router = APIRouter(prefix="/students", tags=["Students"])
password_hash = PasswordHash.recommended()


def safe(student: Student, email=None):
    """Student fields safe to return; never expose password or face encoding."""
    return {
        key: getattr(student, key)
        for key in [
            "student_id",
            "user_id",
            "enrollment_no",
            "fname",
            "lname",
            "department_id",
            "course_id",
            "semester",
            "division",
            "face_registered",
        ]
    } | {
        "email": email
    }


def _validate_student_data(data: dict):
    if not isinstance(data, dict):
        raise HTTPException(
            status_code=400,
            detail="Student data must be a JSON object"
        )

    required = [
        "username",
        "password",
        "email",
        "enrollment_no",
        "fname",
        "lname",
        "department_id",
        "course_id",
        "semester",
    ]

    missing = [key for key in required if data.get(key) in (None, "")]

    if missing:
        raise HTTPException(
            status_code=400,
            detail="Missing required fields: " + ", ".join(missing)
        )

    if len(str(data["password"])) < 8:
        raise HTTPException(
            status_code=400,
            detail="Password must be at least 8 characters"
        )

    try:
        data["department_id"] = int(data["department_id"])
        data["course_id"] = int(data["course_id"])
        data["semester"] = int(data["semester"])
    except (TypeError, ValueError):
        raise HTTPException(
            status_code=400,
            detail="Department, course and semester must be valid numbers"
        )

    # Never accept face data from the client during account creation.
    data.pop("face_encoding", None)
    data.pop("face_registered", None)


def _create_student_account(db: Session, data: dict):
    """Create login + student profile atomically, initially without a face."""
    _validate_student_data(data)

    duplicate_user = db.query(User).filter(
        (User.username == data["username"]) |
        (User.email == data["email"])
    ).first()

    if duplicate_user:
        raise HTTPException(
            status_code=409,
            detail="Username or email already exists"
        )

    duplicate_enrollment = db.query(Student).filter(
        Student.enrollment_no == data["enrollment_no"]
    ).first()

    if duplicate_enrollment:
        raise HTTPException(
            status_code=409,
            detail="Enrollment number already exists"
        )

    department = db.query(Department).filter(
        Department.department_id == data["department_id"]
    ).first()

    if department is None:
        raise HTTPException(
            status_code=400,
            detail="Selected department was not found"
        )

    course = db.query(Course).filter(
        Course.course_id == data["course_id"]
    ).first()

    if course is None:
        raise HTTPException(
            status_code=400,
            detail="Selected course was not found"
        )

    if course.department_id != data["department_id"]:
        raise HTTPException(
            status_code=400,
            detail="Selected course does not belong to the selected department"
        )

    user = User(
        username=str(data["username"]).strip(),
        password=password_hash.hash(str(data["password"])),
        email=str(data["email"]).strip(),
        userroleid=3
    )

    db.add(user)
    db.flush()  # obtains user_id without committing

    profile_fields = [
        "enrollment_no",
        "fname",
        "lname",
        "address",
        "city",
        "contact_number",
        "department_id",
        "course_id",
        "semester",
        "division",
    ]

    profile = {
        key: data[key]
        for key in profile_fields
        if key in data
    }

    student = Student(
        user_id=user.user_id,
        **profile,
        face_encoding=None,
        face_registered=False
    )

    db.add(student)
    db.commit()
    db.refresh(student)

    return student


@router.post(
    "/admin-create",
    status_code=201,
    dependencies=[Depends(get_current_admin)]
)
def admin_create_student(
    data: dict = Body(...),
    db: Session = Depends(get_db)
):
    """Admin creates both the student's login account and student profile."""
    try:
        student = _create_student_account(db, dict(data))

        return {
            "message": "Student account and profile created successfully. Face registration is pending.",
            "student": safe(student, data.get("email"))
        }

    except HTTPException:
        db.rollback()
        raise

    except Exception as error:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Could not create student account. Check the supplied details."
        ) from error


@router.post("/register-with-face", status_code=201)
def register_student_without_face(
    student_data: str = Form(...),
    db: Session = Depends(get_db)
):
    """Student self-registration. Face enrollment happens after login."""

    try:
        data = json.loads(student_data)

    except (TypeError, ValueError):
        raise HTTPException(
            status_code=400,
            detail="Invalid student_data JSON"
        )

    try:
        student = _create_student_account(db, data)

        return {
            "message": "Student registered successfully. You can log in and register your face separately.",
            "student": safe(student, data.get("email"))
        }

    except HTTPException:
        db.rollback()
        raise

    except Exception as error:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Student registration failed. Verify the supplied details."
        ) from error


@router.get("/me")
def get_my_profile(
    current_student: Student = Depends(get_current_student),
    db: Session = Depends(get_db)
):
    """Return authenticated student's read-only profile."""

    user = db.query(User).filter(
        User.user_id == current_student.user_id
    ).first()

    department = db.query(Department).filter(
        Department.department_id == current_student.department_id
    ).first()

    course = db.query(Course).filter(
        Course.course_id == current_student.course_id
    ).first()

    if user is None:
        raise HTTPException(
            status_code=404,
            detail="Student user account not found"
        )

    return {
        "student_id": current_student.student_id,
        "user_id": current_student.user_id,
        "username": user.username,
        "email": user.email,
        "enrollment_no": current_student.enrollment_no,
        "fname": current_student.fname,
        "lname": current_student.lname,
        "full_name": f"{current_student.fname} {current_student.lname}".strip(),
        "address": current_student.address,
        "city": current_student.city,
        "contact_number": current_student.contact_number,
        "department_id": current_student.department_id,
        "department_name": department.department_name if department else None,
        "course_id": current_student.course_id,
        "course_name": course.course_name if course else None,
        "semester": current_student.semester,
        "division": current_student.division,
        "face_registered": bool(current_student.face_registered),
    }


@router.get("/", dependencies=[Depends(get_current_admin)])
def get_all(db: Session = Depends(get_db)):
    """Return all students with their email from the users table."""

    results = (
        db.query(Student, User.email)
        .join(User, Student.user_id == User.user_id)
        .all()
    )

    return [
        safe(student, email)
        for student, email in results
    ]


@router.get("/{record_id}", dependencies=[Depends(get_current_admin)])
def get_one(
    record_id: int,
    db: Session = Depends(get_db)
):
    """Return one student with their email from the users table."""

    result = (
        db.query(Student, User.email)
        .join(User, Student.user_id == User.user_id)
        .filter(Student.student_id == record_id)
        .first()
    )

    if result is None:
        raise HTTPException(
            status_code=404,
            detail="Student not found"
        )

    student, email = result

    return safe(student, email)


@router.put("/{record_id}", dependencies=[Depends(get_current_admin)])
def update(
    record_id: int,
    data: dict = Body(...),
    db: Session = Depends(get_db)
):
    student = db.query(Student).filter(
        Student.student_id == record_id
    ).first()

    if student is None:
        raise HTTPException(
            status_code=404,
            detail="Student not found"
        )

    allowed = [
        "enrollment_no",
        "fname",
        "lname",
        "address",
        "city",
        "contact_number",
        "department_id",
        "course_id",
        "semester",
        "division",
    ]

    try:
        for key in allowed:
            if key in data:
                setattr(student, key, data[key])

        db.commit()
        db.refresh(student)

        user = db.query(User).filter(
            User.user_id == student.user_id
        ).first()

        return safe(
            student,
            user.email if user else None
        )

    except Exception as error:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Could not update student profile"
        ) from error


@router.delete("/{record_id}", dependencies=[Depends(get_current_admin)])
def delete(
    record_id: int,
    db: Session = Depends(get_db)
):
    student = db.query(Student).filter(
        Student.student_id == record_id
    ).first()

    if student is None:
        raise HTTPException(
            status_code=404,
            detail="Student not found"
        )

    try:
        # Keep user and student lifecycle consistent.
        # Related attendance rows may prevent deletion.
        user = db.query(User).filter(
            User.user_id == student.user_id
        ).first()

        db.delete(student)

        if user is not None:
            db.delete(user)

        db.commit()

        return {
            "message": "Student and login account deleted successfully"
        }

    except Exception as error:
        db.rollback()

        raise HTTPException(
            status_code=400,
            detail="Could not delete student; related records may exist"
        ) from error
