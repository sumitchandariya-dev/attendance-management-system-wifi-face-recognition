from datetime import datetime, timedelta
from sqlalchemy import func
from models import Subject, Classroom, LectureSession
from repositories import lecture_session_repository


def get_all_records(db): return lecture_session_repository.get_all(db)
def get_record_by_id(db, record_id): return lecture_session_repository.get_by_id(db, record_id)
def create_record(db, data): return lecture_session_repository.create(db, data)
def update_record(db, record_id, data): return lecture_session_repository.update(db, record_id, data)
def delete_record(db, record_id): return lecture_session_repository.delete(db, record_id)


def create_teacher_session(db, teacher_id, subject_id, classroom_id):
    subject = db.query(Subject).filter(Subject.subject_id == subject_id, Subject.teacher_id == teacher_id).first()
    if not subject: raise ValueError('Subject not found or not assigned to this teacher')
    classroom = db.query(Classroom).filter(Classroom.classroom_id == classroom_id).first()
    if not classroom: raise ValueError('Classroom not found')
    now = datetime.now()
    day_prefix = now.strftime('%y%m%d')
    count = db.query(func.count(LectureSession.session_id)).filter(LectureSession.session_id.like(f'S{day_prefix}%')).scalar() or 0
    session_id = f'S{day_prefix}{count+1:04d}'
    session = LectureSession(
        session_id=session_id,
        teacher_id=teacher_id,
        subject_id=subject_id,
        classroom_id=classroom_id,
        session_date=now.date(),
        start_time=now,
        end_time=now + timedelta(minutes=10),
        duration_minutes=10,
        session_type='REGULAR',
        status='SCHEDULED'
    )
    db.add(session); db.commit(); db.refresh(session)
    return session


def create_manual_session(db, teacher_id, subject_id, classroom_id):

    subject = db.query(Subject).filter(
        Subject.subject_id == subject_id,
        Subject.teacher_id == teacher_id
    ).first()

    if not subject:
        raise ValueError("Subject not found or not assigned to this teacher")

    classroom = db.query(Classroom).filter(
        Classroom.classroom_id == classroom_id
    ).first()

    if not classroom:
        raise ValueError("Classroom not found")

    now = datetime.now()
    day_prefix = now.strftime('%y%m%d')

    count = db.query(func.count(LectureSession.session_id)).filter(
        LectureSession.session_id.like(f'S{day_prefix}%')
    ).scalar() or 0

    session_id = f'S{day_prefix}{count + 1:04d}'

    session = LectureSession(
        session_id=session_id,
        teacher_id=teacher_id,
        subject_id=subject_id,
        classroom_id=classroom_id,
        session_date=now.date(),
        start_time=now,
        end_time=now,
        duration_minutes=0,
        session_type='MANUAL',
        status='SCHEDULED'
    )

    db.add(session)
    db.commit()
    db.refresh(session)

    return session


def start_session(db, session_id, teacher_id):
    session = lecture_session_repository.get_by_id(db, session_id)
    if not session: raise ValueError('Lecture session not found')
    if int(session.teacher_id) != int(teacher_id): raise ValueError("You cannot start another teacher's session")
    if session.session_type == 'MANUAL':
        raise ValueError("Manual sessions cannot be started as regular sessions")
    if str(session.status).upper() != 'SCHEDULED': raise ValueError('Only scheduled sessions can be started')
    now = datetime.now(); session.start_time = now; session.end_time = now + timedelta(minutes=10)
    session.session_date = now.date(); session.duration_minutes = 10; session.status = 'ACTIVE'
    db.commit(); db.refresh(session); return session


def stop_session(db, session_id, teacher_id):
    session = lecture_session_repository.get_by_id(db, session_id)
    if not session: raise ValueError('Lecture session not found')
    if int(session.teacher_id) != int(teacher_id): raise ValueError("You cannot stop another teacher's session")
    if str(session.status).upper() != 'ACTIVE': raise ValueError('Only active sessions can be stopped')
    now = datetime.now(); session.end_time = now; session.closed_at = now; session.status = 'CLOSED'
    db.commit(); db.refresh(session); return session


def get_active_sessions(db):
    now = datetime.now(); sessions = lecture_session_repository.get_active_sessions(db); active=[]
    for session in sessions:
        if session.session_type == 'MANUAL':
            continue
        if session.end_time <= now:
            session.status = 'EXPIRED'
            session.closed_at = now
        else:
            active.append(session)
    db.commit(); return active


def join_session(db, session_id, student):

    # 1. Find session using entered Session ID
    session = lecture_session_repository.get_by_id(db, session_id)

    if not session:
        raise ValueError("Invalid Session ID")


    if session.session_type == "MANUAL":
        raise ValueError("Manual sessions do not support student joining")

    # 2. Check whether session is active
    if str(session.status).upper() != "ACTIVE":
        raise ValueError("This session is not active")

    # 3. Check session expiry
    now = datetime.now()

    if session.end_time <= now:
        session.status = "EXPIRED"
        session.closed_at = now
        db.commit()
        raise ValueError("Session has expired")

    # 4. Get subject details
    subject = db.query(Subject).filter(
        Subject.subject_id == session.subject_id
    ).first()

    if not subject:
        raise ValueError("Subject not found")

    # 5. Check student course and semester eligibility
    if subject.course_id != student.course_id:
        raise ValueError("You are not eligible for this session")

    if subject.semester != student.semester:
        raise ValueError("You are not eligible for this session")

    # 6. Return validated session
    return session
