
"""
Service functions for FaceVerification.
Includes CRUD, face registration and face verification.
"""

import json
from datetime import datetime

import cv2
import numpy as np
from deepface import DeepFace

from models import LectureSession
from repositories import face_verification_repository
from services.session_utils import require_active_session


MODEL_NAME = "Facenet"
DETECTOR_BACKEND = "opencv"
FACE_MATCH_THRESHOLD = 0.30


# ---------------- CRUD FUNCTIONS ----------------

def get_all_records(db):
    return face_verification_repository.get_all(db)


def get_record_by_id(db, record_id):
    return face_verification_repository.get_by_id(db, record_id)


def create_record(db, data):
    return face_verification_repository.create(db, data)


def update_record(db, record_id, data):
    return face_verification_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return face_verification_repository.delete(db, record_id)


# ---------------- FACE EMBEDDING ----------------

def get_face_embedding(image_bytes):

    image_array = np.frombuffer(image_bytes, dtype=np.uint8)

    image = cv2.imdecode(
        image_array,
        cv2.IMREAD_COLOR
    )

    if image is None:
        raise ValueError("Invalid image file")

    faces = DeepFace.represent(
        img_path=image,
        model_name=MODEL_NAME,
        detector_backend=DETECTOR_BACKEND,
        enforce_detection=True,
        align=True
    )

    if len(faces) == 0:
        raise ValueError("No face detected")

    if len(faces) > 1:
        raise ValueError(
            "Only one face should be visible in the image"
        )

    return faces[0]["embedding"]


# ---------------- FACE REGISTRATION ----------------

def register_face(db, student, image_bytes):

    embedding = get_face_embedding(image_bytes)

    student.face_encoding = json.dumps(embedding)
    student.face_registered = True

    db.commit()
    db.refresh(student)

    return {
        "registered": True,
        "message": "Face registered successfully"
    }


# ---------------- FACE VERIFICATION ----------------

def verify_face(db, student, session_id, image_bytes):

    # 1. Check lecture session
    session = db.query(LectureSession).filter(
        LectureSession.session_id == session_id
    ).first()

    if session is None:
        return {
            "verified": False,
            "message": "Invalid session ID"
        }

    try:
        require_active_session(db, session)
    except ValueError as error:
        return {"verified": False, "message": str(error)}

    # 2. Check Wi-Fi verification
    wifi_verified = (
        face_verification_repository.has_successful_wifi(
            db,
            student.student_id,
            session_id
        )
    )

    if not wifi_verified:
        return {
            "verified": False,
            "message": "Complete Wi-Fi verification first"
        }

    # 3. Check registered face
    if not student.face_registered or not student.face_encoding:
        return {
            "verified": False,
            "message": "Please register your face first"
        }

    # 4. Generate submitted face embedding
    unknown_embedding = get_face_embedding(image_bytes)

    # 5. Load registered embedding
    known_embedding = json.loads(student.face_encoding)

    known = np.array(known_embedding, dtype=np.float64)
    unknown = np.array(unknown_embedding, dtype=np.float64)

    if known.shape != unknown.shape:
        raise ValueError("Stored face data is invalid")

    # 6. Calculate cosine distance
    denominator = np.linalg.norm(known) * np.linalg.norm(unknown)

    if denominator == 0:
        raise ValueError("Invalid face embedding")

    similarity = float(
        np.dot(known, unknown) / denominator
    )

    distance = 1.0 - similarity

    verified = distance <= FACE_MATCH_THRESHOLD

    result = "SUCCESS" if verified else "FAILED"

    message = (
        "Face verification successful"
        if verified
        else "Face does not match"
    )

    # 7. Save verification result
    verification_data = {
        "student_id": student.student_id,
        "session_id": session_id,
        "verified_at": datetime.now(),
        "result": result,
        "result_note": message
    }

    face_verification_repository.create(
        db,
        verification_data
    )

    return {
        "verified": verified,
        "message": message,
        "distance": round(distance, 4)
    }
