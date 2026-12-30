
from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session
from database import get_db
from dependencies.auth_dependency import (
    get_current_admin,
    get_current_teacher,
    get_current_student
)
from services import lecture_session_service
from .common import to_dict, to_list
from pydantic import BaseModel, Field


class JoinSessionRequest(BaseModel):
    session_id: str = Field(..., min_length=1, max_length=20)


router = APIRouter(
    prefix='/lecture_sessions',
    tags=['Lecture Sessions']
)


def get_session_details(db: Session, session):
    from models import Subject, Classroom, Teacher

    subject = db.query(Subject).filter(
        Subject.subject_id == session.subject_id
    ).first()

    classroom = db.query(Classroom).filter(
        Classroom.classroom_id == session.classroom_id
    ).first()

    # Prefer teacher assigned directly to the lecture session.
    # Fall back to the teacher assigned to the subject.
    teacher_id = session.teacher_id

    if not teacher_id and subject:
        teacher_id = subject.teacher_id

    teacher = None

    if teacher_id is not None:
        teacher = db.query(Teacher).filter(
            Teacher.teacher_id == teacher_id
        ).first()

    teacher_name = None

    if teacher:
        teacher_name = f'{teacher.fname} {teacher.lname}'.strip()

    return {
        'session_id': session.session_id,
        'teacher_id': teacher_id,
        'subject_id': session.subject_id,
        'classroom_id': session.classroom_id,
        'session_date': session.session_date,
        'start_time': session.start_time,
        'end_time': session.end_time,
        'duration_minutes': session.duration_minutes,
        'status': session.status,
        'subject_name': subject.subject_name if subject else None,
        'room_name': classroom.room_name if classroom else None,
        'building_name': classroom.building_name if classroom else None,
        'teacher_name': teacher_name,
    }


@router.get('/active')
def get_active_sessions(
    db: Session = Depends(get_db),
    current_student=Depends(get_current_student)
):
    sessions = lecture_session_service.get_active_sessions(db)

    result = []

    for session in sessions:
        details = get_session_details(db, session)

        if (
            details['subject_id'] is None
            or details['subject_name'] is None
        ):
            continue

        from models import Subject

        subject = db.query(Subject).filter(
            Subject.subject_id == session.subject_id
        ).first()

        if not subject:
            continue

        if (
            subject.course_id != current_student.course_id
            or subject.semester != current_student.semester
        ):
            continue

        result.append({
            **to_dict(session),
            **details,
        })

    return result


@router.get('/my-subjects')
def my_subjects(
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    from models import Subject

    return to_list(
        db.query(Subject).filter(
            Subject.teacher_id == teacher.teacher_id
        ).all()
    )


@router.get('/teacher/active')
def teacher_active_sessions(
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    from datetime import datetime
    from models import Subject, Classroom

    sessions = lecture_session_service.get_active_sessions(db)

    result = []
    now = datetime.now()

    for session in sessions:
        if int(session.teacher_id) != int(teacher.teacher_id):
            continue

        subject = db.query(Subject).filter(
            Subject.subject_id == session.subject_id
        ).first()

        classroom = db.query(Classroom).filter(
            Classroom.classroom_id == session.classroom_id
        ).first()

        if not session.end_time:
            remaining_seconds = 0
        else:
            remaining_seconds = max(
                0,
                int((session.end_time - now).total_seconds())
            )

        result.append({
            "session_id": session.session_id,
            "subject_id": session.subject_id,
            "subject_name": subject.subject_name if subject else None,
            "classroom_id": session.classroom_id,
            "room_name": classroom.room_name if classroom else None,
            "building_name": (
                classroom.building_name if classroom else None
            ),
            "start_time": (
                session.start_time.isoformat()
                if session.start_time else None
            ),
            "end_time": (
                session.end_time.isoformat()
                if session.end_time else None
            ),
            "duration_minutes": session.duration_minutes,
            "status": session.status,
            "remaining_seconds": remaining_seconds,
            "remaining_minutes": (remaining_seconds + 59) // 60
        })

    return result


@router.get('/classrooms')
def teacher_classrooms(
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    from models import Classroom

    rows = db.query(Classroom).order_by(
        Classroom.building_name,
        Classroom.room_name
    ).all()

    return [
        {
            'classroom_id': row.classroom_id,
            'room_name': row.room_name,
            'building_name': row.building_name
        }
        for row in rows
    ]


@router.post('/teacher/create', status_code=201)
def teacher_create_session(
    data: dict = Body(...),
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    try:
        session = lecture_session_service.create_teacher_session(
            db,
            teacher.teacher_id,
            int(data['subject_id']),
            int(data['classroom_id'])
        )

        return {
            'message': 'Lecture session created. Start it when ready.',
            'session': to_dict(session)
        }

    except (ValueError, KeyError, TypeError) as e:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(e))


@router.post('/teacher/manual-create', status_code=201)
def teacher_create_manual_session(
    data: dict = Body(...),
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    try:
        session = lecture_session_service.create_manual_session(
            db,
            teacher.teacher_id,
            int(data['subject_id']),
            int(data['classroom_id'])
        )

        return {
            'message': 'Manual attendance session created successfully',
            'session': to_dict(session)
        }

    except (ValueError, KeyError, TypeError) as e:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(e))


@router.post('/join')
def student_join_session(
    data: JoinSessionRequest,
    db: Session = Depends(get_db),
    student=Depends(get_current_student)
):
    try:
        session = lecture_session_service.join_session(
            db,
            data.session_id.strip(),
            student
        )

        return {
            "message": "You have successfully joined the attendance session.",
            "session": get_session_details(db, session)
        }

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get('/{session_id}/students')
def teacher_session_students(
    session_id: str,
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    from models import Student, Subject

    session = lecture_session_service.get_record_by_id(
        db,
        session_id
    )

    if not session:
        raise HTTPException(
            status_code=404,
            detail='Lecture session not found'
        )

    if int(session.teacher_id) != int(teacher.teacher_id):
        raise HTTPException(
            status_code=403,
            detail='You can view only your own session students'
        )

    subject = db.query(Subject).filter(
        Subject.subject_id == session.subject_id
    ).first()

    if not subject:
        return []

    students = db.query(Student).filter(
        Student.course_id == subject.course_id,
        Student.semester == subject.semester
    ).order_by(
        Student.fname,
        Student.lname
    ).all()

    return [
        {
            'student_id': s.student_id,
            'enrollment_no': s.enrollment_no,
            'fname': s.fname,
            'lname': s.lname
        }
        for s in students
    ]


@router.post('/{session_id}/start')
def start_session(
    session_id: str,
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    try:
        session = lecture_session_service.start_session(
            db,
            session_id,
            teacher.teacher_id
        )

        return {
            'message': 'Lecture session started successfully',
            'session': to_dict(session)
        }

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post('/{session_id}/stop')
def stop_session(
    session_id: str,
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    try:
        session = lecture_session_service.stop_session(
            db,
            session_id,
            teacher.teacher_id
        )

        return {
            'message': 'Lecture session stopped successfully',
            'session': to_dict(session)
        }

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get('/', dependencies=[Depends(get_current_admin)])
def get_all_records(db: Session = Depends(get_db)):
    return to_list(
        lecture_session_service.get_all_records(db)
    )


@router.get('/{record_id}', dependencies=[Depends(get_current_admin)])
def get_record(
    record_id: str,
    db: Session = Depends(get_db)
):
    record = lecture_session_service.get_record_by_id(
        db,
        record_id
    )

    if not record:
        raise HTTPException(
            status_code=404,
            detail='Lecture session not found'
        )

    return to_dict(record)


@router.post(
    '/',
    status_code=201,
    dependencies=[Depends(get_current_admin)]
)
def create_record(
    data: dict = Body(...),
    db: Session = Depends(get_db)
):
    try:
        return to_dict(
            lecture_session_service.create_record(db, data)
        )

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail='Could not create lecture session'
        ) from e


@router.put(
    '/{record_id}',
    dependencies=[Depends(get_current_admin)]
)
def update_record(
    record_id: str,
    data: dict = Body(...),
    db: Session = Depends(get_db)
):
    try:
        record = lecture_session_service.update_record(
            db,
            record_id,
            data
        )

        if not record:
            raise HTTPException(
                status_code=404,
                detail='Lecture session not found'
            )

        return to_dict(record)

    except HTTPException:
        raise

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail='Could not update lecture session'
        ) from e


@router.delete(
    '/{record_id}',
    dependencies=[Depends(get_current_admin)]
)
def delete_record(
    record_id: str,
    db: Session = Depends(get_db)
):
    if not lecture_session_service.delete_record(
        db,
        record_id
    ):
        raise HTTPException(
            status_code=404,
            detail='Lecture session not found'
        )

    return {'message': 'Lecture session deleted'}
