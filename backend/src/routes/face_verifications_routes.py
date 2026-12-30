
"""API routes for FaceVerification records."""

from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
    UploadFile,
    File
)

from sqlalchemy.orm import Session

from database import get_db
from dependencies.auth_dependency import get_current_admin
from dependencies.auth_dependency import get_current_student
from services import face_verification_service
from .common import to_dict, to_list


router = APIRouter(
    prefix="/face_verifications",
    tags=["Face Verifications"]
)

MAX_IMAGE_SIZE = 5 * 1024 * 1024


# ---------------- IMAGE VALIDATION ----------------

async def read_and_validate_image(image: UploadFile):

    if image.content_type not in ["image/jpeg", "image/png"]:
        raise HTTPException(
            status_code=400,
            detail="Only JPG and PNG images are allowed"
        )

    image_bytes = await image.read()

    if not image_bytes:
        raise HTTPException(
            status_code=400,
            detail="Image file is empty"
        )

    if len(image_bytes) > MAX_IMAGE_SIZE:
        raise HTTPException(
            status_code=400,
            detail="Image size must not exceed 5 MB"
        )

    return image_bytes


# ---------------- GET ALL RECORDS ----------------

@router.get("/", dependencies=[Depends(get_current_admin)])
def get_all_records(db: Session = Depends(get_db)):

    records = face_verification_service.get_all_records(db)

    return to_list(records)


# ---------------- GET RECORD BY ID ----------------

@router.get("/{record_id}", dependencies=[Depends(get_current_admin)])
def get_record(
    record_id: int,
    db: Session = Depends(get_db)
):

    record = face_verification_service.get_record_by_id(
        db,
        record_id
    )

    if record is None:
        raise HTTPException(
            status_code=404,
            detail="FaceVerification record not found"
        )

    return to_dict(record)


# ---------------- REGISTER FACE ----------------

@router.post("/register")
async def register_face(
    image: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_student=Depends(get_current_student)
):

    image_bytes = await read_and_validate_image(image)

    try:

        result = face_verification_service.register_face(
            db,
            current_student,
            image_bytes
        )

        return result

    except ValueError as error:

        db.rollback()

        raise HTTPException(
            status_code=400,
            detail=str(error)
        )

    except Exception as error:

        db.rollback()

        print("FACE REGISTRATION ERROR:", error)

        raise HTTPException(
            status_code=500,
            detail="Face registration failed due to a server error"
        )


# ---------------- VERIFY FACE ----------------

@router.post("/verify")
async def verify_face(
    session_id: str,
    image: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_student=Depends(get_current_student)
):

    image_bytes = await read_and_validate_image(image)

    try:

        result = face_verification_service.verify_face(
            db,
            current_student,
            session_id,
            image_bytes
        )

        return result

    except ValueError as error:

        db.rollback()

        raise HTTPException(
            status_code=400,
            detail=str(error)
        )

    except Exception as error:

        db.rollback()

        print("FACE VERIFICATION ERROR:", error)

        raise HTTPException(
            status_code=500,
            detail="Face verification failed due to a server error"
        )
