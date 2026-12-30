# Attendance Management System — Services Guide

This folder is written for a beginner-friendly FastAPI + SQLAlchemy backend and is based on the schema in `attendance_management_final.sql` (`attendance_management_db`). It uses your existing tables; it does **not** create or recreate them.

## Repository vs service

- **Repository** (`repositories/`) = simple database operations such as get, insert, update, and delete.
- **Service** (`services/`) = rules for how the system should work. For example, attendance is accepted only after enrollment, Wi-Fi, and face checks pass.
- **Route** (`main.py`, to be added) = receives an HTTP request from Flutter and calls a service.

Most service functions raise `ValueError` when a rule is broken. When API routes are added, those errors should be returned to Flutter as a clear 400/404 response instead of an unhandled server error.

## What each database table is for

| Database table | What it stores | Main service logic |
|---|---|---|
| `departments` | University departments such as Computing or Science Technology. | `department_service.py` checks required names/codes and prevents deleting a department that is still being used. |
| `courses` | Courses such as BCA and MCA, linked to a department. | `course_service.py` checks the department and course name/code/duration. |
| `users` | Admin, teacher, and student accounts and their profile/role information. | `user_service.py` checks roles, required account details, and duplicate usernames/emails. |
| `subjects` | Subjects, semester, department/course, and assigned teacher. | `subject_service.py` checks that an assigned teacher really has the TEACHER role and that the selected course belongs to the selected department. |
| `classrooms` | Room/building details and the Wi-Fi SSID configured for that room. | `classroom_service.py` validates room and Wi-Fi settings. |
| `student_enrollments` | Which student is enrolled in which subject for an academic year. | `student_enrollment_service.py` rejects non-students and duplicate enrollments. |
| `lecture_sessions` | A particular lecture's teacher, subject, classroom, start/end time, and status. | `lecture_session_service.py` starts sessions, closes them, expires timed-out sessions, and records absent students when a session closes. |
| `wifi_verifications` | A history record of the Wi-Fi name submitted during a student's check. | `wifi_verification_service.py` compares the submitted SSID against the room's configured SSID and saves SUCCESS/FAILED. |
| `face_verifications` | A history record of the face-check result for a student and session. | `face_verification_service.py` records SUCCESS/FAILED results and keeps the verification history. |
| `attendance` | The final attendance result per student per session, including automatic/manual status and check flags. | `attendance_service.py` checks enrollment, successful Wi-Fi/face logs, duplicate attendance, and teacher overrides. |
| `attendance_reports` | A saved summary for a date range, optionally for one subject. | `attendance_report_service.py` counts present/absent attendance rows and saves a report snapshot. |

## Normal attendance workflow

1. Admin sets up departments, courses, users, subjects, classrooms, and subject enrollments.
2. The assigned teacher starts a session. The default duration is 2 minutes.
3. A student submits the Wi-Fi SSID; the Wi-Fi service stores the result in `wifi_verifications`.
4. A face-recognition component supplies its result; the face service stores it in `face_verifications`.
5. `attendance_service.mark_attendance()` records `PRESENT` only if the student is enrolled and the latest Wi-Fi and face checks both succeeded.
6. When the teacher closes the session, enrolled students without an attendance row are marked `ABSENT`. Timed-out sessions can be closed with `lecture_session_service.close_expired_sessions()`.
7. The report service summarizes closed/expired sessions for the selected date range.

## Important implementation limits

- **Face recognition is not implemented by these service files.** `record_result()` only stores a result supplied by a later face-recognition component. Do not pass `success=True` unless an actual face comparison has succeeded. A successful result is also rejected when `users.face_registered` is false.
- **Wi-Fi SSID matching is not proof of exact classroom location.** If the entire campus shares one SSID, matching it cannot prove the student is physically in a particular room. The service intentionally records this simple check but does not claim stronger location security.
- Demo credentials from the SQL file are plaintext. This is only appropriate for local project testing; a real login feature must use password hashing.
- Reports include closed/expired sessions only. Present/absent counts are attendance records across those sessions; `total_students` is the number of distinct students represented in the records.
- The service files are not yet connected to FastAPI endpoints. You can test the database connection with your existing `/test-db` route while building the endpoints next.

## Example: calling a service from Python

```python
from database import SessionLocal
from services import department_service

db = SessionLocal()
try:
    departments = department_service.get_all(db)
    print(departments)
finally:
    db.close()
```

When adding real API routes, FastAPI should create the database session per request and close it after the service call. Never connect Flutter directly to MySQL; Flutter calls FastAPI, and FastAPI calls these services.
