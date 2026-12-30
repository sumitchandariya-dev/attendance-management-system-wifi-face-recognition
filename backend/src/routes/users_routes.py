"""API routes for User records."""

from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session

from database import get_db
from dependencies.auth_dependency import get_current_admin
from services import user_service

router = APIRouter(prefix="/users", tags=["Users"], dependencies=[Depends(get_current_admin)])


def user_to_safe_dict(user):
    return {
        "user_id": user.user_id,
        "username": user.username,
        "email": user.email,
        "userroleid": user.userroleid,
    }


@router.get("/")
def get_all_records(db: Session = Depends(get_db)):
    records = user_service.get_all_records(db)
    return [user_to_safe_dict(record) for record in records]


@router.get("/{record_id}")
def get_record(record_id: int, db: Session = Depends(get_db)):
    record = user_service.get_record_by_id(db, record_id)
    if record is None:
        raise HTTPException(status_code=404, detail="User record not found")
    return user_to_safe_dict(record)


@router.post("/", status_code=201)
def create_record(data: dict = Body(...), db: Session = Depends(get_db)):
    try:
        record = user_service.create_record(db, data)
        return user_to_safe_dict(record)
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not create User record. Check required fields and related IDs.") from error


@router.put("/{record_id}")
def update_record(record_id: int, data: dict = Body(...), db: Session = Depends(get_db)):
    try:
        record = user_service.update_record(db, record_id, data)
        if record is None:
            raise HTTPException(status_code=404, detail="User record not found")
        return user_to_safe_dict(record)
    except HTTPException:
        raise
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not update User record. Check the supplied fields.") from error


@router.delete("/{record_id}")
def delete_record(record_id: int, db: Session = Depends(get_db)):
    try:
        deleted = user_service.delete_record(db, record_id)
        if not deleted:
            raise HTTPException(status_code=404, detail="User record not found")
        return {"message": "User record deleted successfully"}
    except HTTPException:
        raise
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not delete User record. It may be referenced by another record.") from error
