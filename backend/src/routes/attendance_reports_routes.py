from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
from models import LectureSession
from dependencies.auth_dependency import get_current_admin_or_teacher
from services import attendance_report_service

router = APIRouter(prefix="/attendance_reports", tags=["Attendance Reports"])


@router.get("/session/{session_id}")
def get_session_report(
    session_id: str,
    db: Session = Depends(get_db),
    current_user=Depends(get_current_admin_or_teacher),
):
    session = db.query(LectureSession).filter(
        LectureSession.session_id == session_id
    ).first()
    if session is None:
        raise HTTPException(status_code=404, detail="Lecture session not found")

    if (
        current_user["role"] == "TEACHER"
        and current_user["teacher"].teacher_id != session.teacher_id
    ):
        raise HTTPException(
            status_code=403,
            detail="You can only view reports for your own lectures",
        )

    return attendance_report_service.get_session_report(db, session_id)
