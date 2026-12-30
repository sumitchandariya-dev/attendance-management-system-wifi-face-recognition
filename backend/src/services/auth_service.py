from datetime import datetime, timedelta, timezone
import os

import jwt
from pwdlib import PasswordHash

from models import UserRole, Student, Teacher, Admin
from repositories import user_repository


password_hash = PasswordHash.recommended()

JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60


def verify_user_password(db, user, password):
    stored_password = user.password or ""

    if stored_password.startswith("$argon2id$"):
        return password_hash.verify(password, stored_password)

    # Legacy plaintext password support: migrate it after a successful login.
    password_valid = password == stored_password
    if password_valid:
        hashed_password = password_hash.hash(password)
        user_repository.update_password(db, user.user_id, hashed_password)

    return password_valid


def generate_token(user_id, role_name):
    secret_key = os.getenv("JWT_SECRET_KEY")
    if not secret_key:
        raise RuntimeError("JWT_SECRET_KEY is not configured")

    current_time = datetime.now(timezone.utc)
    payload = {
        "sub": str(user_id),
        "role": role_name,
        "exp": current_time + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    }

    return jwt.encode(payload, secret_key, algorithm=JWT_ALGORITHM)


def _get_role_profile(db, user, role_name):
    role_name = role_name.upper()

    if role_name == "ADMIN":
        profile = db.query(Admin).filter(Admin.user_id == user.user_id).first()
        if profile is None:
            raise ValueError("Admin record not found")
        return {"admin_id": profile.admin_id}

    if role_name == "TEACHER":
        profile = db.query(Teacher).filter(Teacher.user_id == user.user_id).first()
        if profile is None:
            raise ValueError("Teacher record not found")
        return {"teacher_id": profile.teacher_id}

    if role_name == "STUDENT":
        profile = user_repository.get_student_by_user_id(db, user.user_id)
        if profile is None:
            raise ValueError("Student record not found")
        return {"student_id": profile.student_id}

    raise ValueError("This account has an unsupported role")


def login_user(db, username, password):
    """Authenticate any supported account and return role information for app routing."""
    user = user_repository.get_by_username(db, username)
    if user is None:
        raise ValueError("Invalid username or password")

    role = db.query(UserRole).filter(
        UserRole.role_id == user.userroleid
    ).first()

    if role is None:
        raise ValueError("User role not found")

    role_name = str(role.role_name).upper()
    expected_roles = {1: "ADMIN", 2: "TEACHER", 3: "STUDENT"}

    # Protect against an unexpected/misconfigured role_id mapping.
    expected_role_name = expected_roles.get(role.role_id)
    if expected_role_name is None or expected_role_name != role_name:
        raise ValueError("User role configuration is invalid")

    if not verify_user_password(db, user, password):
        raise ValueError("Invalid username or password")

    profile_data = _get_role_profile(db, user, role_name)
    token = generate_token(user.user_id, role_name)

    db.commit()

    response = {
        "message": f"{role_name.title()} login successful",
        "access_token": token,
        "token_type": "bearer",
        "user_id": user.user_id,
        "role_id": role.role_id,
        "role_name": role_name
    }
    response.update(profile_data)
    return response


# Backward-compatible role-specific service functions.
def login_student(db, username, password):
    result = login_user(db, username, password)
    if result["role_name"] != "STUDENT":
        raise ValueError("Only students can access this login")
    return result


def login_teacher(db, username, password):
    result = login_user(db, username, password)
    if result["role_name"] != "TEACHER":
        raise ValueError("Only teachers can access this login")
    return result


def login_admin(db, username, password):
    result = login_user(db, username, password)
    if result["role_name"] != "ADMIN":
        raise ValueError("Only administrators can access this login")
    return result
