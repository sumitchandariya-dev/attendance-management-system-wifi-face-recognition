"""API routes for Department records."""

from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session

from database import get_db
from dependencies.auth_dependency import get_current_admin
from services import department_service
from .common import to_dict, to_list

router = APIRouter(prefix="/departments", tags=["Departments"], dependencies=[Depends(get_current_admin)])


@router.get("/")
def get_all_records(db: Session = Depends(get_db)):
    records = department_service.get_all_records(db)
    return to_list(records)


@router.get("/{record_id}")
def get_record(record_id: int, db: Session = Depends(get_db)):
    record = department_service.get_record_by_id(db, record_id)
    if record is None:
        raise HTTPException(status_code=404, detail="Department record not found")
    return to_dict(record)


@router.post("/", status_code=201)
def create_record(data: dict = Body(...), db: Session = Depends(get_db)):
    try:
        record = department_service.create_record(db, data)
        return to_dict(record)
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not create Department record. Check required fields and related IDs.") from error


@router.put("/{record_id}")
def update_record(record_id: int, data: dict = Body(...), db: Session = Depends(get_db)):
    try:
        record = department_service.update_record(db, record_id, data)
        if record is None:
            raise HTTPException(status_code=404, detail="Department record not found")
        return to_dict(record)
    except HTTPException:
        raise
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not update Department record. Check the supplied fields.") from error


@router.delete("/{record_id}")
def delete_record(record_id: int, db: Session = Depends(get_db)):
    try:
        deleted = department_service.delete_record(db, record_id)
        if not deleted:
            raise HTTPException(status_code=404, detail="Department record not found")
        return {"message": "Department record deleted successfully"}
    except HTTPException:
        raise
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not delete Department record. It may be referenced by another record.") from error
