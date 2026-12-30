from fastapi import FastAPI
from sqlalchemy import text
from database import engine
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
    auth_routes,
    wifi_settings_routes,
)

app = FastAPI(title="Attendance Management System")


@app.get("/")
def home():
    return {
        "message": "Attendance System API is running",
        "docs": "/docs"
    }


@app.get("/test-db")
def test_database():
    """Check MySQL database connection."""
    try:
        with engine.connect() as connection:
            db_name = connection.execute(
                text("SELECT DATABASE()")
            ).scalar()

        return {
            "message": "MySQL connected successfully",
            "database": db_name
        }

    except Exception as error:
        print("Database error:", error)

        return {
            "message": "Database connection failed. Check your .env settings."
        }


# Register all API routes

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
app.include_router(auth_routes.router)
app.include_router(wifi_settings_routes.router)