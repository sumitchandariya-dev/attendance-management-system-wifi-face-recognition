# models.py
# SQLAlchemy mapping for the existing attendance_management_db schema.
# This file does not create, drop, or alter MySQL tables.

from sqlalchemy import (
    Boolean, CheckConstraint, Column, Date, DateTime, Enum, ForeignKey,
    ForeignKeyConstraint, Integer, Numeric, SmallInteger, String,
    UniqueConstraint, Text, text
)
from database import Base


class Department(Base):
    __tablename__ = "departments"
    department_id = Column(Integer, primary_key=True, autoincrement=True)
    department_name = Column(String(100), nullable=False, unique=True)
    department_code = Column(String(10), nullable=False, unique=True)


class Course(Base):
    __tablename__ = "courses"
    course_id = Column(Integer, primary_key=True, autoincrement=True)
    course_name = Column(String(50), nullable=False, unique=True)
    course_code = Column(String(10), nullable=False, unique=True)
    department_id = Column(Integer, ForeignKey("departments.department_id"), nullable=False)
    duration_years = Column(SmallInteger, nullable=False)


class UserRole(Base):
    __tablename__ = "user_roles"
    role_id = Column(Integer, primary_key=True, autoincrement=False)
    role_name = Column(String(30), nullable=False, unique=True)


class User(Base):
    __tablename__ = "users"
    user_id = Column(Integer, primary_key=True, autoincrement=True)
    username = Column(String(60), nullable=False, unique=True)
    password = Column(String(255), nullable=False)
    email = Column(String(150), nullable=False, unique=True)
    userroleid = Column(Integer, ForeignKey("user_roles.role_id"), nullable=False)


class Admin(Base):
    __tablename__ = "admins"
    admin_id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.user_id"), nullable=False, unique=True)
    fname = Column(String(60), nullable=False)
    lname = Column(String(60), nullable=False)
    address = Column(String(255), nullable=True)
    city = Column(String(80), nullable=True)
    contact_number = Column(String(20), nullable=True)


class Teacher(Base):
    __tablename__ = "teachers"
    teacher_id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.user_id"), nullable=False, unique=True)
    employee_id = Column(String(30), nullable=False, unique=True)
    fname = Column(String(60), nullable=False)
    lname = Column(String(60), nullable=False)
    address = Column(String(255), nullable=True)
    city = Column(String(80), nullable=True)
    contact_number = Column(String(20), nullable=True)
    department_id = Column(Integer, ForeignKey("departments.department_id"), nullable=False)


class Student(Base):
    __tablename__ = "students"
    student_id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.user_id"), nullable=False, unique=True)
    enrollment_no = Column(String(30), nullable=False, unique=True)
    fname = Column(String(60), nullable=False)
    lname = Column(String(60), nullable=False)
    address = Column(String(255), nullable=True)
    city = Column(String(80), nullable=True)
    contact_number = Column(String(20), nullable=True)
    department_id = Column(Integer, ForeignKey("departments.department_id"), nullable=False)
    course_id = Column(Integer, ForeignKey("courses.course_id"), nullable=False)
    semester = Column(SmallInteger, nullable=False)
    division = Column(String(10), nullable=True)
    face_registered = Column(Boolean, nullable=False, default=False, server_default="0")
    face_encoding = Column(Text, nullable=True)


class Subject(Base):
    __tablename__ = "subjects"
    subject_id = Column(Integer, primary_key=True, autoincrement=True)
    subject_name = Column(String(120), nullable=False)
    subject_code = Column(String(20), nullable=False, unique=True)
    department_id = Column(Integer, ForeignKey("departments.department_id"), nullable=False)
    course_id = Column(Integer, ForeignKey("courses.course_id"), nullable=False)
    semester = Column(SmallInteger, nullable=False)
    teacher_id = Column(Integer, ForeignKey("teachers.teacher_id"), nullable=False)


class Classroom(Base):
    __tablename__ = "classrooms"
    classroom_id = Column(Integer, primary_key=True, autoincrement=True)
    room_name = Column(String(30), nullable=False, unique=True)
    building_name = Column(String(80), nullable=False)
    authorized_wifi_ssid = Column(String(100), nullable=False)
    notes = Column(String(255), nullable=True)


class LectureSession(Base):
    __tablename__ = "lecture_sessions"
    __table_args__ = (
        UniqueConstraint("session_id", "teacher_id", "classroom_id", name="uq_session_context"),
        CheckConstraint("end_time >= start_time", name="ck_session_time"),
    )
    session_id = Column(String(20), primary_key=True)
    teacher_id = Column(Integer, ForeignKey("teachers.teacher_id"), nullable=False)
    subject_id = Column(Integer, ForeignKey("subjects.subject_id"), nullable=False)
    classroom_id = Column(Integer, ForeignKey("classrooms.classroom_id"), nullable=False)
    session_date = Column(Date, nullable=False)
    start_time = Column(DateTime, nullable=False)
    end_time = Column(DateTime, nullable=False)
    duration_minutes = Column(SmallInteger, nullable=False, default=10, server_default="10")
    session_type = Column(
        Enum("REGULAR", "MANUAL", name="lecture_session_type"),
        nullable=False,
        default="REGULAR",
        server_default="REGULAR"
    )
    status = Column(
        Enum("SCHEDULED", "ACTIVE", "CLOSED", "EXPIRED", name="lecture_session_status"),
        nullable=False, default="SCHEDULED", server_default="SCHEDULED"
    )
    closed_at = Column(DateTime, nullable=True)


class FaceVerification(Base):
    __tablename__ = "face_verifications"
    face_verification_id = Column(Integer, primary_key=True, autoincrement=True)
    student_id = Column(Integer, ForeignKey("students.student_id"), nullable=False)
    session_id = Column(String(20), ForeignKey("lecture_sessions.session_id"), nullable=False)
    verified_at = Column(DateTime, nullable=False)
    result = Column(Enum("SUCCESS", "FAILED", name="face_verification_result"), nullable=False)
    result_note = Column(String(150), nullable=True)



class WifiVerification(Base):
    __tablename__ = "wifi_verifications"

    wifi_verification_id = Column(Integer, primary_key=True, autoincrement=True)
    student_id = Column(Integer, ForeignKey("students.student_id"), nullable=False)
    session_id = Column(String(20), ForeignKey("lecture_sessions.session_id"), nullable=False)

    network_ssid = Column(String(100), nullable=False)
    device_ip = Column(String(45), nullable=True)
    gateway_ip = Column(String(45), nullable=True)
    subnet_mask = Column(String(45), nullable=True)

    verified_at = Column(DateTime, nullable=False)
    result = Column(
        Enum("SUCCESS", "FAILED", name="wifi_verification_result"),
        nullable=False
    )
    result_note = Column(String(150), nullable=True)


class WifiSetting(Base):
    __tablename__ = "wifi_settings"

    settings_id = Column(SmallInteger, primary_key=True, autoincrement=False)
    authorized_wifi_ssid = Column(String(100), nullable=False)
    gateway_ip = Column(String(45), nullable=False)
    subnet_mask = Column(String(45), nullable=False)
    configured_by = Column(Integer, ForeignKey("users.user_id"), nullable=True)
    configured_at = Column(DateTime, nullable=False)
    updated_at = Column(DateTime, nullable=False)


class Attendance(Base):
    __tablename__ = "attendance"
    __table_args__ = (
        UniqueConstraint("session_id", "student_id", name="uq_attendance_student_session"),
        ForeignKeyConstraint(
            ["session_id", "teacher_id", "classroom_id"],
            ["lecture_sessions.session_id", "lecture_sessions.teacher_id",
             "lecture_sessions.classroom_id"],
            name="fk_attendance_session_context",
        ),
    )
    attendance_id = Column(Integer, primary_key=True, autoincrement=True)
    session_id = Column(String(20), nullable=False)
    teacher_id = Column(Integer, nullable=False)
    classroom_id = Column(Integer, nullable=False)
    student_id = Column(Integer, ForeignKey("students.student_id"), nullable=False)
    marked_at = Column(DateTime, nullable=False)
    status = Column(
        Enum("PRESENT", "ABSENT", "MANUALLY_PRESENT", "MANUALLY_ABSENT",
             name="attendance_status"),
        nullable=False
    )
    wifi_verified = Column(Boolean, nullable=False, default=False, server_default="0")
    face_verified = Column(Boolean, nullable=False, default=False, server_default="0")
    remarks = Column(String(255), nullable=True)


class AttendanceReport(Base):
    __tablename__ = "attendance_reports"
    __table_args__ = (
        ForeignKeyConstraint(
            ["session_id", "teacher_id", "classroom_id"],
            ["lecture_sessions.session_id", "lecture_sessions.teacher_id",
             "lecture_sessions.classroom_id"],
            name="fk_reports_session_context",
        ),
        CheckConstraint("to_date >= from_date", name="ck_report_date_range"),
    )
    report_id = Column(Integer, primary_key=True, autoincrement=True)
    report_title = Column(String(150), nullable=False)
    generated_by = Column(Integer, ForeignKey("users.user_id"), nullable=False)
    session_id = Column(String(20), nullable=False)
    teacher_id = Column(Integer, nullable=False)
    classroom_id = Column(Integer, nullable=False)
    subject_id = Column(Integer, ForeignKey("subjects.subject_id"), nullable=False)
    from_date = Column(Date, nullable=False)
    to_date = Column(Date, nullable=False)
    total_students = Column(Integer, nullable=False, default=0, server_default="0")
    present_count = Column(Integer, nullable=False, default=0, server_default="0")
    absent_count = Column(Integer, nullable=False, default=0, server_default="0")
    attendance_percentage = Column(Numeric(5, 2), nullable=False, default=0.00, server_default="0.00")
    generated_at = Column(DateTime, nullable=False)



class AttendanceAuditLog(Base):
    __tablename__ = "attendance_audit_logs"

    audit_id = Column(Integer, primary_key=True, autoincrement=True)

    attendance_id = Column(
        Integer,
        ForeignKey("attendance.attendance_id"),
        nullable=False
    )

    teacher_id = Column(
        Integer,
        ForeignKey("teachers.teacher_id"),
        nullable=False
    )

    old_status = Column(String(30), nullable=True)
    new_status = Column(String(30), nullable=False)

    changed_at = Column(
        DateTime,
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP")
    )
