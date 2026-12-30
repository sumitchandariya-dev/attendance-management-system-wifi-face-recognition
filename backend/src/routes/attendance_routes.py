"""Attendance marking, student history and teacher manual correction."""
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session
from sqlalchemy import func, case
from database import get_db
from dependencies.auth_dependency import get_current_admin, get_current_student, get_current_teacher
from models import Attendance, LectureSession, Subject, Student, AttendanceAuditLog
from services import attendance_service
from .common import to_dict, to_list

router=APIRouter(prefix='/attendance',tags=['Attendance'])

@router.get('/', dependencies=[Depends(get_current_admin)])
def get_all(db:Session=Depends(get_db)): return to_list(attendance_service.get_all_records(db))

@router.post('/mark')
def mark_attendance(session_id:str,db:Session=Depends(get_db),student=Depends(get_current_student)):
    try: return {'message':'Attendance marked successfully','attendance':to_dict(attendance_service.mark_attendance(db,session_id,student.student_id))}
    except ValueError as e: db.rollback(); raise HTTPException(400,str(e))
    except Exception as e: db.rollback(); raise HTTPException(500,'Could not mark attendance') from e

@router.get('/my-history')
def my_history(db:Session=Depends(get_db),student=Depends(get_current_student)):
    rows=db.query(Attendance, LectureSession, Subject).join(LectureSession,Attendance.session_id==LectureSession.session_id).join(Subject,LectureSession.subject_id==Subject.subject_id).filter(Attendance.student_id==student.student_id).order_by(LectureSession.session_date.desc(),Attendance.marked_at.desc()).all()
    return [{'attendance_id':a.attendance_id,'session_id':a.session_id,'subject_id':sub.subject_id,'subject_name':sub.subject_name,'session_date':str(sess.session_date),'marked_at':a.marked_at.isoformat() if a.marked_at else None,'status':str(a.status),'remarks':a.remarks} for a,sess,sub in rows]

@router.get('/my-summary')
def my_summary(db:Session=Depends(get_db),student=Depends(get_current_student)):
    subjects=db.query(Subject).filter(Subject.course_id==student.course_id, Subject.semester==student.semester).all()
    result=[]; total_held=0; total_present=0
    for subject in subjects:
        sessions=db.query(LectureSession).filter(LectureSession.subject_id==subject.subject_id, LectureSession.status.in_(['CLOSED','EXPIRED','ACTIVE'])).all()
        held=len(sessions); session_ids=[x.session_id for x in sessions]
        attended=db.query(Attendance).filter(Attendance.student_id==student.student_id, Attendance.session_id.in_(session_ids), Attendance.status.in_(['PRESENT','MANUALLY_PRESENT'])).count() if session_ids else 0
        total_held+=held; total_present+=attended
        result.append({'subject_id':subject.subject_id,'subject_name':subject.subject_name,'total_lectures':held,'present':attended,'absent':max(held-attended,0),'percentage':round(attended*100/held,2) if held else 0})
    return {'subjects':result,'total_lectures':total_held,'present':total_present,'absent':max(total_held-total_present,0),'percentage':round(total_present*100/total_held,2) if total_held else 0}


# --------------------------------------------------
# TEACHER MANUAL ATTENDANCE
# --------------------------------------------------

def get_manual_session(db, session_id, teacher_id):
    session = db.query(LectureSession).filter(
        LectureSession.session_id == session_id
    ).first()

    if not session:
        raise HTTPException(404, "Lecture session not found")

    if int(session.teacher_id) != int(teacher_id):
        raise HTTPException(403, "You can access only your own sessions")

    # This lookup is shared by the teacher's Update Attendance screen.
    # It intentionally supports both REGULAR and MANUAL lecture sessions.
    return session


def get_eligible_students(db, session):
    subject = db.query(Subject).filter(
        Subject.subject_id == session.subject_id
    ).first()

    if not subject:
        raise HTTPException(404, "Subject not found")

    students = db.query(Student).filter(
        Student.course_id == subject.course_id,
        Student.semester == subject.semester
    ).order_by(Student.fname, Student.lname).all()

    return students


# 1. FETCH STUDENTS AND THEIR CURRENT ATTENDANCE
@router.get('/manual/{session_id}')
def get_manual_attendance(
    session_id: str,
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    session = get_manual_session(
        db, session_id, teacher.teacher_id
    )

    students = get_eligible_students(db, session)

    records = db.query(Attendance).filter(
        Attendance.session_id == session_id
    ).all()

    attendance_map = {
        record.student_id: record
        for record in records
    }

    result = []

    for student in students:
        record = attendance_map.get(student.student_id)

        result.append({
            "student_id": student.student_id,
            "enrollment_no": student.enrollment_no,
            "fname": student.fname,
            "lname": student.lname,
            "attendance_id": record.attendance_id if record else None,
            "status": record.status if record else None,
            "remarks": record.remarks if record else None
        })

    return {
        "session_id": session.session_id,
        "session_type": session.session_type,
        "session_status": session.status,
        "students": result
    }


# 2. SAVE ALL STUDENTS' ATTENDANCE AND CLOSE SESSION
@router.post('/manual/{session_id}/save')
def save_manual_attendance(
    session_id: str,
    data: dict = Body(...),
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    try:
        session = get_manual_session(
            db, session_id, teacher.teacher_id
        )

        if str(session.status).upper() != "SCHEDULED":
            raise HTTPException(
                400, "Manual attendance has already been saved or closed"
            )

        items = data.get("students")

        if not isinstance(items, list) or not items:
            raise HTTPException(400, "Students list is required")

        eligible_students = get_eligible_students(db, session)
        eligible_ids = {s.student_id for s in eligible_students}

        submitted_ids = []
        prepared = []

        for item in items:
            student_id = int(item["student_id"])
            status = str(item["status"]).upper()

            if student_id in submitted_ids:
                raise HTTPException(400, "Duplicate student in request")

            if student_id not in eligible_ids:
                raise HTTPException(
                    400, f"Student {student_id} is not eligible"
                )

            if status not in ("PRESENT", "ABSENT"):
                raise HTTPException(
                    400, "Status must be PRESENT or ABSENT"
                )

            submitted_ids.append(student_id)
            prepared.append((student_id, status, item.get("remarks")))

        if set(submitted_ids) != eligible_ids:
            raise HTTPException(
                400, "Please submit attendance for every eligible student"
            )

        existing = db.query(Attendance).filter(
            Attendance.session_id == session_id
        ).first()

        if existing:
            raise HTTPException(
                409, "Attendance records already exist for this session"
            )

        now = datetime.now()

        for student_id, status, remarks in prepared:
            record = Attendance(
                session_id=session.session_id,
                teacher_id=session.teacher_id,
                classroom_id=session.classroom_id,
                student_id=student_id,
                marked_at=now,
                status=(
                    "MANUALLY_PRESENT"
                    if status == "PRESENT"
                    else "MANUALLY_ABSENT"
                ),
                wifi_verified=False,
                face_verified=False,
                remarks=str(remarks or "Teacher manual attendance")[:255]
            )
            db.add(record)

        # Close the manual session only after all records are prepared.
        session.status = "CLOSED"
        session.closed_at = now
        session.end_time = now

        db.commit()

        return {
            "message": "Manual attendance saved and session closed",
            "session_id": session_id,
            "total_students": len(prepared)
        }

    except HTTPException:
        db.rollback()
        raise
    except (KeyError, TypeError, ValueError) as e:
        db.rollback()
        raise HTTPException(400, f"Invalid attendance data: {str(e)}")
    except Exception as e:
        db.rollback()
        raise HTTPException(
            500, "Could not save manual attendance"
        ) from e


# 3. UPDATE EXISTING ATTENDANCE AFTER SESSION CLOSURE
@router.put('/manual/{session_id}/update')
def update_manual_attendance(
    session_id: str,
    data: dict = Body(...),
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    try:
        session = get_manual_session(
            db, session_id, teacher.teacher_id
        )

        session_status = str(session.status).upper().split(".")[-1]
        if session_status not in ("CLOSED", "EXPIRED"):
            raise HTTPException(
                400, "Attendance can be updated only after the session is closed or expired"
            )

        items = data.get("students")

        if not isinstance(items, list) or not items:
            raise HTTPException(400, "Students list is required")

        eligible_students = get_eligible_students(db, session)
        eligible_ids = {s.student_id for s in eligible_students}

        submitted_ids = set()
        updates = []

        for item in items:
            student_id = int(item["student_id"])
            raw_status = str(item["status"]).upper().split(".")[-1]
            if raw_status in ("PRESENT", "MANUALLY_PRESENT"):
                status = "PRESENT"
            elif raw_status in ("ABSENT", "MANUALLY_ABSENT"):
                status = "ABSENT"
            else:
                status = raw_status

            if student_id in submitted_ids:
                raise HTTPException(400, "Duplicate student in request")

            if student_id not in eligible_ids:
                raise HTTPException(
                    400, f"Student {student_id} is not eligible"
                )

            if status not in ("PRESENT", "ABSENT"):
                raise HTTPException(
                    400, "Status must be PRESENT or ABSENT"
                )

            record = db.query(Attendance).filter(
                Attendance.session_id == session_id,
                Attendance.student_id == student_id
            ).first()

            # A regular session may have no attendance row for a student
            # who was absent or did not complete verification. Allow the
            # teacher to create that row as an explicit manual correction.
            new_status = (
                "MANUALLY_PRESENT"
                if status == "PRESENT"
                else "MANUALLY_ABSENT"
            )

            submitted_ids.add(student_id)
            updates.append((record, student_id, new_status, item.get("remarks")))

        changed_count = 0

        for record, student_id, new_status, remarks in updates:
            if record is None:
                # Insert a teacher override for students with no original row.
                db.add(Attendance(
                    session_id=session.session_id,
                    teacher_id=session.teacher_id,
                    classroom_id=session.classroom_id,
                    student_id=student_id,
                    marked_at=datetime.now(),
                    status=new_status,
                    wifi_verified=False,
                    face_verified=False,
                    remarks=str(remarks or "Teacher updated attendance")[:255]
                ))
                changed_count += 1
                continue

            old_status = str(record.status).upper().split(".")[-1]

            if old_status != new_status:
                audit = AttendanceAuditLog(
                    attendance_id=record.attendance_id,
                    teacher_id=teacher.teacher_id,
                    old_status=old_status,
                    new_status=new_status,
                    changed_at=datetime.now()
                )
                db.add(audit)
                changed_count += 1

            record.status = new_status
            if remarks is not None:
                record.remarks = str(remarks)[:255]

        db.commit()

        return {
            "message": "Attendance updated successfully",
            "session_id": session_id,
            "updated_students": len(updates),
            "status_changes_logged": changed_count
        }

    except HTTPException:
        db.rollback()
        raise
    except (KeyError, TypeError, ValueError) as e:
        db.rollback()
        raise HTTPException(400, f"Invalid attendance data: {str(e)}")
    except Exception as e:
        db.rollback()
        raise HTTPException(
            500, "Could not update manual attendance"
        ) from e


@router.get('/teacher/history')
def teacher_attendance_history(
    db: Session = Depends(get_db),
    teacher=Depends(get_current_teacher)
):
    from models import Classroom

    sessions = (
        db.query(LectureSession, Subject, Classroom)
        .join(Subject, LectureSession.subject_id == Subject.subject_id)
        .join(Classroom, LectureSession.classroom_id == Classroom.classroom_id)
        .filter(
            LectureSession.teacher_id == teacher.teacher_id,
            LectureSession.status.in_(["CLOSED", "EXPIRED"])
        )
        .order_by(
            LectureSession.session_date.desc(),
            LectureSession.start_time.desc()
        )
        .all()
    )

    history = []
    for session, subject, classroom in sessions:
        eligible_count = db.query(func.count(Student.student_id)).filter(
            Student.course_id == subject.course_id,
            Student.semester == subject.semester
        ).scalar() or 0

        records = db.query(Attendance).filter(
            Attendance.session_id == session.session_id
        ).all()

        present = sum(
            1 for record in records
            if str(record.status).upper().split(".")[-1]
            in ("PRESENT", "MANUALLY_PRESENT")
        )

        history.append({
            "session_id": session.session_id,
            "subject_id": subject.subject_id,
            "subject_name": subject.subject_name,
            "classroom_id": classroom.classroom_id,
            "room_name": classroom.room_name,
            "building_name": classroom.building_name,
            "session_date": str(session.session_date),
            "session_type": str(session.session_type).upper().split(".")[-1],
            "session_status": str(session.status).upper().split(".")[-1],
            "total_students": eligible_count,
            "present": present,
            "absent": max(eligible_count - present, 0)
        })

    return history

@router.get('/{record_id}',dependencies=[Depends(get_current_admin)])
def get_one(record_id:int,db:Session=Depends(get_db)):
    r=attendance_service.get_record_by_id(db,record_id)
    if not r: raise HTTPException(404,'Attendance record not found')
    return to_dict(r)
