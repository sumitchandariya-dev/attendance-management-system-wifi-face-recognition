# Attendance Management System - Routes

This folder contains FastAPI route modules for the current 14-table database.

## Folder contents

There is one route file for each model/table, plus `common.py` and `__init__.py`.

## How routes work

Flutter -> FastAPI Route -> Service -> Repository -> SQLAlchemy Model -> MySQL

- Routes receive HTTP requests and return HTTP responses.
- Services apply application rules.
- Repositories perform database operations.
- Models map Python classes to existing MySQL tables.

## Install

1. Extract this ZIP.
2. Copy the `routes` folder into the backend root, alongside `models.py`,
   `database.py`, `repositories`, and `services`.
3. Do not run `Base.metadata.create_all()`; the database already exists.

## Add routers to main.py

Add the following to your backend `main.py`:

```python
from fastapi import FastAPI
from routes import (
    departments_routes,
    courses_routes,
    user_roles_routes,
    users_routes,
    admins_routes,
    teachers_routes,
    students_routes,
    subjects_routes,
    classrooms_routes,
    lecture_sessions_routes,
    face_verifications_routes,
    wifi_verifications_routes,
    attendance_routes,
    attendance_reports_routes,
)

app = FastAPI(title="Attendance Management System API")

app.include_router(departments_routes.router)
app.include_router(courses_routes.router)
app.include_router(user_roles_routes.router)
app.include_router(users_routes.router)
app.include_router(admins_routes.router)
app.include_router(teachers_routes.router)
app.include_router(students_routes.router)
app.include_router(subjects_routes.router)
app.include_router(classrooms_routes.router)
app.include_router(lecture_sessions_routes.router)
app.include_router(face_verifications_routes.router)
app.include_router(wifi_verifications_routes.router)
app.include_router(attendance_routes.router)
app.include_router(attendance_reports_routes.router)
```

Run the backend from the folder containing `main.py`:

```bash
uvicorn main:app --reload
```

Then open:

`http://127.0.0.1:8000/docs`

## Available endpoints

For most resource routes:
- `GET /resource/` - list records
- `GET /resource/{record_id}` - get one record
- `POST /resource/` - create
- `PUT /resource/{record_id}` - update
- `DELETE /resource/{record_id}` - delete

`lecture_sessions` uses a string `session_id`. Other listed IDs are integers.

Face verification, Wi-Fi verification, and attendance currently expose GET endpoints only.
Their write endpoints are intentionally withheld until trusted verification and
attendance business rules are implemented. Do not create fake SUCCESS records from
Flutter.

## Important development/security notes

- These are starter routes for local development, not production-secured APIs.
- Authentication and role-based authorization have not been added yet. Do not expose
  this API publicly or deploy it as-is.
- The generic `users` POST route is only a temporary development endpoint. It does
  not hash passwords. Before using real accounts, implement password hashing and
  dedicated registration/login endpoints. The password field is excluded from
  returned API data, but that alone does not make account handling secure.
- Generic CRUD endpoints can bypass business rules. In later steps, restrict admin,
  teacher, and student actions using authentication and authorization.
- Wi-Fi and face verification must be performed/validated by trusted backend logic.
  Flutter must not be allowed to send `wifi_verified=true` or `face_verified=true`
  as proof.
- Attendance marking, session start/close, login/register, and secure verification
  APIs will be added in later steps.
