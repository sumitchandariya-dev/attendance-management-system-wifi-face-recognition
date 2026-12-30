# Attendance Management System - Services

This folder is the application-logic layer between API routes and repositories.

## Included services

- department_service.py
- course_service.py
- user_role_service.py
- user_service.py
- admin_service.py
- teacher_service.py
- student_service.py
- subject_service.py
- classroom_service.py
- lecture_session_service.py
- face_verification_service.py
- wifi_verification_service.py
- attendance_service.py
- attendance_report_service.py
- __init__.py

## Why services?

A route receives a request from Flutter. The service handles application rules and
then calls a repository. The repository performs the database query using a model.

Example flow:

Flutter -> Route -> Service -> Repository -> models.py / SQLAlchemy -> MySQL

## Common functions

Most service files contain:

- `get_all_records(db)`
- `get_record_by_id(db, record_id)`
- `create_record(db, data)`
- `update_record(db, record_id, data)`
- `delete_record(db, record_id)`

These functions call the matching repository. Later, validations and business rules
can be added to the service without putting them in the route.

## Attendance service

`attendance_service.py` includes a starter `mark_attendance()` function. It checks
that the session exists and is active, the student exists, the student's course and
semester match the session subject, both verification flags are true, and duplicate
attendance is not already present.

Important limitations before using it in a real app:

1. The Wi-Fi and face flags must be produced by trusted backend verification logic.
   Do not accept `wifi_verified=True` or `face_verified=True` directly from Flutter.
2. The function is a starter example. It does not itself capture a face or inspect
   the device's actual Wi-Fi connection.
3. The duplicate check currently reads attendance records and is suitable only as
   simple starter code. The database unique constraint on `(session_id, student_id)`
   remains the final protection against duplicates.
4. The attendance insert expects the model/database to provide `marked_at` defaults.
   If your schema has no default, add `marked_at` to the data before calling create.
5. The session status comparison supports common string/enum representations. Confirm
   it against your exact SQLAlchemy model before production use.

## Installation

1. Extract this ZIP.
2. Copy the `services` folder into your backend project, alongside `repositories`.
3. Keep `models.py` in the backend root folder.
4. Import a service in a route, for example:

```python
from services import student_service

students = student_service.get_all_records(db)
```

Do not call `Base.metadata.create_all()`; these services do not create or alter tables.
