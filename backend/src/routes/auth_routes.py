from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session

from database import get_db
from services import auth_service


router = APIRouter(prefix="/auth", tags=["Authentication"])


class LoginRequest(BaseModel):
    username: str
    password: str


@router.post("/login")
def login(
    data: LoginRequest,
    db: Session = Depends(get_db)
):
    """Common login endpoint for Admin, Teacher, and Student."""
    try:
        return auth_service.login_user(db, data.username, data.password)

    except ValueError as error:
        db.rollback()
        raise HTTPException(status_code=401, detail=str(error))

    except RuntimeError as error:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(error))

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Login failed due to a server error"
        )


# Keep the old endpoints temporarily so any existing tests or clients continue working.
@router.post("/student-login")
def student_login(
    data: LoginRequest,
    db: Session = Depends(get_db)
):
    try:
        return auth_service.login_student(db, data.username, data.password)
    except ValueError as error:
        db.rollback()
        raise HTTPException(status_code=401, detail=str(error))
    except Exception:
        db.rollback()
        raise HTTPException(status_code=500, detail="Login failed due to a server error")


@router.post("/teacher-login")
def teacher_login(
    data: LoginRequest,
    db: Session = Depends(get_db)
):
    try:
        return auth_service.login_teacher(db, data.username, data.password)
    except ValueError as error:
        db.rollback()
        raise HTTPException(status_code=401, detail=str(error))
    except Exception:
        db.rollback()
        raise HTTPException(status_code=500, detail="Login failed due to a server error")


@router.post("/admin-login")
def admin_login(
    data: LoginRequest,
    db: Session = Depends(get_db)
):
    try:
        return auth_service.login_admin(db, data.username, data.password)
    except ValueError as error:
        db.rollback()
        raise HTTPException(status_code=401, detail=str(error))
    except Exception:
        db.rollback()
        raise HTTPException(status_code=500, detail="Login failed due to a server error")
