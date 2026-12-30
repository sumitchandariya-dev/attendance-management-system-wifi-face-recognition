# Routes folder — beginner guide

python -m uvicorn main:app --reload for running the backend(server start)

The `routes/` folder contains the HTTP endpoints that Flutter will call. A route receives a request, validates its JSON with `schemas.py`, calls the matching function in `services/`, and returns the result. Business rules stay in `services/`; basic database operations stay in `repositories/`.

## Folder contents

- `departments.py` — create, list, view, update, and delete departments.
- `courses.py` — manage BCA/MCA and other courses configured in MySQL.
- `users.py` — manage student, teacher, and admin accounts. Responses never include the password field.
- `subjects.py` — subjects and their assigned teachers.
- `classrooms.py` — rooms and their configured Wi-Fi SSID.
- `enrollments.py` — student-to-subject enrollments.
- `sessions.py` — start, list, view, and close lecture attendance sessions.
- `wifi_verifications.py` — record Wi-Fi SSID checks.
- `face_verifications.py` — record a face-check result.
- `attendance.py` — automatic attendance marking and teacher override.
- `reports.py` — generate and list attendance summaries.
- `schemas.py` — request JSON fields and basic validation.
- `common.py` — small helper functions shared by routes.

## Main endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/` | Check that the API is running |
| GET | `/test-db` | Check MySQL connection |
| GET / POST | `/departments` | List or create departments |
| GET / POST | `/courses` | List or create courses |
| GET / POST | `/users` | List or create user accounts |
| GET / POST | `/subjects` | List or create subjects |
| GET / POST | `/classrooms` | List or create classrooms |
| GET / POST | `/enrollments` | List or create enrollments |
| GET / POST | `/sessions` | List sessions or start one |
| GET | `/sessions/active` | List active sessions; closes expired sessions first |
| POST | `/sessions/{session_id}/close` | Close a session and mark unrecorded enrolled students absent |
| POST | `/wifi-verifications/verify` | Check a submitted SSID against the classroom setting |
| POST | `/face-verifications/verify` | Record a face-verification result (the recognition engine is not integrated yet) |
| POST | `/attendance/mark` | Mark attendance if enrollment, Wi-Fi, and face checks passed |
| POST | `/attendance/manual` | Teacher manual attendance adjustment |
| POST | `/attendance-reports/generate` | Generate a report for a date range |

Every resource also has GET-by-ID, PATCH, and DELETE routes where useful. The services intentionally prevent deleting some records that are needed for attendance history; verification log deletes are blocked to preserve audit history.

## How to run

1. Copy the `routes/` folder into the same `backend/` folder as `main.py`, `models.py`, `database.py`, `config.py`, `repositories/`, and `services/`.
2. Keep `DB_NAME=attendance_management_db` in `.env` if that is the database created by your SQL file.
3. Activate your existing virtual environment and run:

   ```bash
   python -m uvicorn main:app --reload
   ```

4. Open `http://127.0.0.1:8000/docs` and try the endpoints there.

## Example: start a session

Use `POST /sessions` with JSON like this (replace IDs with real IDs from your database):

```json
{
  "session_id": "session001",
  "teacher_id": 2,
  "subject_id": 1,
  "classroom_id": 1,
  "duration_minutes": 2
}
```

## Example: submit Wi-Fi verification

Use `POST /wifi-verifications/verify`:

```json
{
  "student_id": 5,
  "session_id": "session001",
  "network_ssid": "College-WiFi"
}
```

The submitted SSID is compared with the classroom's `authorized_wifi_ssid`. SSID matching alone cannot prove the phone is physically inside a particular classroom.

## Important prototype limitations

- The face route currently records a supplied `success` value. It does not compare a camera image or run a face-recognition model yet.
- These routes are not yet protected by login/JWT authentication and role-based API permissions. They are for local development; add authentication before deploying or exposing the backend to other devices.
- The existing SQL demo stores simple passwords. Do not use this approach for a real application; use password hashing and a proper login flow.
- `GET /users` and `GET /users/{id}` intentionally omit the password.
- Never call `Base.metadata.create_all()` for this project; use the existing schema from your SQL file.
