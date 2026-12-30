"""API routes for Classroom records."""

from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session

from database import get_db
from dependencies.auth_dependency import get_current_admin
from services import classroom_service
from .common import to_dict, to_list

router = APIRouter(prefix="/classrooms", tags=["Classrooms"], dependencies=[Depends(get_current_admin)])


@router.get("/")
def get_all_records(db: Session = Depends(get_db)):
    records = classroom_service.get_all_records(db)
    return to_list(records)

@router.put("/update-authorized-wifi")
def update_authorized_wifi(
    data: dict = Body(...),
    db: Session = Depends(get_db)
):
    try:
        wifi_ssid = data.get("wifi_ssid", "")

        if not isinstance(wifi_ssid, str) or not wifi_ssid.strip():
            raise HTTPException(
                status_code=400,
                detail="Valid Wi-Fi name is required"
            )

        updated_count = classroom_service.update_wifi_for_all_classrooms(
            db, wifi_ssid
        )

        return {
            "message": "Authorized Wi-Fi updated successfully",
            "wifi_ssid": wifi_ssid.strip(),
            "updated_classrooms": updated_count
        }

    except HTTPException:
        raise

    except ValueError as error:
        db.rollback()
        raise HTTPException(status_code=404, detail=str(error))

    except Exception as error:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Could not update authorized Wi-Fi"
        ) from error

@router.get("/{record_id}")
def get_record(record_id: int, db: Session = Depends(get_db)):
    record = classroom_service.get_record_by_id(db, record_id)
    if record is None:
        raise HTTPException(status_code=404, detail="Classroom record not found")
    return to_dict(record)


@router.post("/", status_code=201)
def create_record(data: dict = Body(...), db: Session = Depends(get_db)):
    try:
        record = classroom_service.create_record(db, data)
        return to_dict(record)
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not create Classroom record. Check required fields and related IDs.") from error


@router.put("/{record_id}")
def update_record(record_id: int, data: dict = Body(...), db: Session = Depends(get_db)):
    try:
        record = classroom_service.update_record(db, record_id, data)
        if record is None:
            raise HTTPException(status_code=404, detail="Classroom record not found")
        return to_dict(record)
    except HTTPException:
        raise
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not update Classroom record. Check the supplied fields.") from error


@router.delete("/{record_id}")
def delete_record(record_id: int, db: Session = Depends(get_db)):
    try:
        deleted = classroom_service.delete_record(db, record_id)
        if not deleted:
            raise HTTPException(status_code=404, detail="Classroom record not found")
        return {"message": "Classroom record deleted successfully"}
    except HTTPException:
        raise
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=400, detail="Could not delete Classroom record. It may be referenced by another record.") from error
