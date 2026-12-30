
"""API routes for WifiVerification records."""

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from database import get_db
from dependencies.auth_dependency import get_current_admin
from dependencies.auth_dependency import get_current_student
from services import wifi_verification_service
from .common import to_dict, to_list


router = APIRouter(
    prefix="/wifi_verifications",
    tags=["Wifi Verifications"]
)


# Request model for Wi-Fi verification

class WifiVerificationRequest(BaseModel):
    session_id: str = Field(..., min_length=1, max_length=20)
    student_wifi_ssid: str = Field(..., min_length=1, max_length=100)
    device_ip: str = Field(..., min_length=1, max_length=45)
    gateway_ip: str = Field(..., min_length=1, max_length=45)
    subnet_mask: str = Field(..., min_length=1, max_length=45)


# Get all Wi-Fi verification records
@router.get("/", dependencies=[Depends(get_current_admin)])
def get_all_records(db: Session = Depends(get_db)):
    records = wifi_verification_service.get_all_records(db)
    return to_list(records)


# Get Wi-Fi verification record by ID
@router.get("/{record_id}", dependencies=[Depends(get_current_admin)])
def get_record(
    record_id: int,
    db: Session = Depends(get_db)
):
    record = wifi_verification_service.get_record_by_id(
        db,
        record_id
    )

    if record is None:
        raise HTTPException(
            status_code=404,
            detail="WifiVerification record not found"
        )

    return to_dict(record)


# Verify student's Wi-Fi using JWT authentication
@router.post("/verify")
def verify_wifi(
    data: WifiVerificationRequest,
    db: Session = Depends(get_db),
    current_student=Depends(get_current_student)
):
    try:
        result = wifi_verification_service.verify_wifi(
            db=db,
            student_id=current_student.student_id,
            session_id=data.session_id,
            student_wifi_ssid=data.student_wifi_ssid,
            device_ip=data.device_ip,
            gateway_ip=data.gateway_ip,
            subnet_mask=data.subnet_mask
        )

        return result

    except Exception as error:
        db.rollback()

        print("WIFI VERIFICATION ERROR:", error)

        raise HTTPException(
            status_code=500,
            detail="Wi-Fi verification failed due to a server error"
        )


# Write endpoints are intentionally not exposed here.
# Verification and attendance writes will be handled through
# the trusted verification and attendance workflow.
