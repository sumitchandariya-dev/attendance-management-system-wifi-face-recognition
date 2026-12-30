# Attendance Management System - Repositories

This folder contains simple SQLAlchemy CRUD functions for all 14 database models.

## Included files

- department_repository.py
- course_repository.py
- user_role_repository.py
- user_repository.py
- admin_repository.py
- teacher_repository.py
- student_repository.py
- subject_repository.py
- classroom_repository.py
- lecture_session_repository.py
- face_verification_repository.py
- wifi_verification_repository.py
- attendance_repository.py
- attendance_report_repository.py
- __init__.py

## Functions in each repository

Every repository provides:

1. `get_all(db)` - gets all records.
2. `get_by_id(db, record_id)` - gets one record using its primary key.
3. `create(db, data)` - inserts a record from a dictionary.
4. `update(db, record_id, data)` - updates a record; returns `None` if not found.
5. `delete(db, record_id)` - deletes a record; returns `True` if deleted, otherwise `False`.

## Installation

1. Extract this ZIP file.
2. Copy the `repositories` folder into your backend project.
3. Keep `models.py` in the backend root folder, alongside `database.py`.
4. Make sure each model class name and primary-key attribute matches your current `models.py`.
5. Import a repository where needed, for example:

```python
from repositories import student_repository

students = student_repository.get_all(db)
```

## Example: create a student

The dictionary keys must match the columns in your `Student` model:

```python
student_data = {
    "user_id": 3,
    "enrollment_no": "MCA001",
    "fname": "Aarav",
    "lname": "Shah",
    "address": "Ahmedabad",
    "city": "Ahmedabad",
    "contact_number": "9876543210",
    "department_id": 1,
    "course_id": 2,
    "semester": 3,
    "division": "A",
    "face_registered": False
}

new_student = student_repository.create(db, student_data)
```

## Important notes

- These files only contain database query/CRUD logic. They do not create or modify database tables.
- Do not run `Base.metadata.create_all()` for the database that already exists.
- `lecture_session_repository.get_by_id(db, record_id)` expects the string `session_id`.
- `user_role_repository.create()` expects `role_id` to be supplied because role IDs are configured as fixed values.
- `create()` expects a dictionary containing valid required fields. Foreign-key values must already exist.
- Database errors such as duplicate unique values or invalid foreign keys will be raised by SQLAlchemy/MySQL. Handle them in your service or route layer.
- The foreign-key and relationship rules remain defined in `models.py` and MySQL.
