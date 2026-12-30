
from datetime import datetime
from models import LectureSession
from repositories import wifi_verification_repository
from services.session_utils import require_active_session


def get_all_records(db):
    return wifi_verification_repository.get_all(db)


def get_record_by_id(db, record_id):
    return wifi_verification_repository.get_by_id(db, record_id)


def create_record(db, data):
    return wifi_verification_repository.create(db, data)


def update_record(db, record_id, data):
    return wifi_verification_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return wifi_verification_repository.delete(db, record_id)


def verify_wifi(
    db,
    student_id,
    session_id,
    student_wifi_ssid,
    device_ip,
    gateway_ip,
    subnet_mask
):

    # 1. Check whether session exists
    session = db.query(LectureSession).filter(
        LectureSession.session_id == session_id
    ).first()

    if session is None:
        return {
            "verified": False,
            "message": "Invalid session ID"
        }

    # 2. Check whether session is active
    try:
        require_active_session(db, session)
    except ValueError as error:
        return {
            "verified": False,
            "message": str(error)
        }

    # 3. Get global authorized Wi-Fi settings
    authorized_wifi = (
        wifi_verification_repository
        .get_authorized_wifi_settings(db)
    )

    if authorized_wifi is None:
        return {
            "verified": False,
            "message": "College Wi-Fi settings are not configured"
        }

    # 4. Validate submitted network details
    if not all(
        isinstance(value, str) and value.strip()
        for value in [
            student_wifi_ssid,
            device_ip,
            gateway_ip,
            subnet_mask
        ]
    ):
        return {
            "verified": False,
            "message": "All Wi-Fi network details are required"
        }

    student_wifi_ssid = student_wifi_ssid.strip()
    device_ip = device_ip.strip()
    gateway_ip = gateway_ip.strip()
    subnet_mask = subnet_mask.strip()

    # 5. Compare submitted details with global settings
    ssid_matches = (
        student_wifi_ssid == authorized_wifi.authorized_wifi_ssid
    )

    gateway_matches = (
        gateway_ip == authorized_wifi.gateway_ip
    )

    subnet_matches = (
        subnet_mask == authorized_wifi.subnet_mask
    )

    verified = (
        ssid_matches
        and gateway_matches
        and subnet_matches
    )

    # 6. Prepare verification result
    if verified:
        result = "SUCCESS"
        message = "Wi-Fi verification successful"
    else:
        result = "FAILED"
        message = "Unauthorized Wi-Fi network"

    # 7. Save verification history
    verification_data = {
        "student_id": student_id,
        "session_id": session_id,
        "network_ssid": student_wifi_ssid,
        "device_ip": device_ip,
        "gateway_ip": gateway_ip,
        "subnet_mask": subnet_mask,
        "verified_at": datetime.now(),
        "result": result,
        "result_note": message
    }

    wifi_verification_repository.create(
        db,
        verification_data
    )

    # 8. Return response
    return {
        "verified": verified,
        "message": message
    }
