import os
import jwt

from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from database import get_db
from models import User, Student, Teacher, Admin, UserRole

security = HTTPBearer(
    scheme_name="BearerAuth",
    bearerFormat="JWT",
    description="Enter your JWT access token"
)
JWT_ALGORITHM = "HS256"


def get_authenticated_user(credentials, db):
    token = credentials.credentials
    secret_key = os.getenv("JWT_SECRET_KEY")
    if not secret_key:
        raise HTTPException(
            status_code=500,
            detail="JWT secret key is not configured"
        )

    try:
        payload = jwt.decode(token, secret_key, algorithms=[JWT_ALGORITHM])
        user_id = int(payload.get("sub"))
        token_role = str(payload.get("role", "")).upper()
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    except (TypeError, ValueError):
        raise HTTPException(status_code=401, detail="Invalid token data")

    user = db.query(User).filter(User.user_id == user_id).first()
    if user is None:
        raise HTTPException(status_code=401, detail="User not found")

    role = db.query(UserRole).filter(
        UserRole.role_id == user.userroleid
    ).first()

    if role is None or str(role.role_name).upper() != token_role:
        raise HTTPException(status_code=403, detail="User role does not match token")

    return user, token_role


def get_current_student(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
):
    user, token_role = get_authenticated_user(credentials, db)
    if token_role != "STUDENT":
        raise HTTPException(status_code=403, detail="Only students can access this API")

    student = db.query(Student).filter(Student.user_id == user.user_id).first()
    if student is None:
        raise HTTPException(status_code=404, detail="Student record not found")
    return student


def get_current_teacher(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
):
    user, token_role = get_authenticated_user(credentials, db)
    if token_role != "TEACHER":
        raise HTTPException(status_code=403, detail="Only teachers can access this API")

    teacher = db.query(Teacher).filter(Teacher.user_id == user.user_id).first()
    if teacher is None:
        raise HTTPException(status_code=404, detail="Teacher record not found")
    return teacher


def get_current_admin(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
):
    user, token_role = get_authenticated_user(credentials, db)
    if token_role != "ADMIN":
        raise HTTPException(status_code=403, detail="Only administrators can access this API")

    admin = db.query(Admin).filter(Admin.user_id == user.user_id).first()
    if admin is None:
        raise HTTPException(status_code=404, detail="Admin record not found")
    return admin


def get_current_admin_or_teacher(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
):
    user, token_role = get_authenticated_user(credentials, db)

    if token_role == "ADMIN":
        admin = db.query(Admin).filter(Admin.user_id == user.user_id).first()
        if admin is None:
            raise HTTPException(status_code=404, detail="Admin record not found")
        return {"role": "ADMIN", "admin": admin, "teacher": None}

    if token_role == "TEACHER":
        teacher = db.query(Teacher).filter(Teacher.user_id == user.user_id).first()
        if teacher is None:
            raise HTTPException(status_code=404, detail="Teacher record not found")
        return {"role": "TEACHER", "admin": None, "teacher": teacher}

    raise HTTPException(
        status_code=403,
        detail="Only administrators or teachers can access this API"
    )
