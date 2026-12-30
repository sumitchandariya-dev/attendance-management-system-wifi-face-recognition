"""
Service functions for Classroom.

Services are called by API routes. They provide a place for application
rules/validation and call the repository for database operations.
"""

from repositories import classroom_repository


def get_all_records(db):
    return classroom_repository.get_all(db)


def get_record_by_id(db, record_id):
    return classroom_repository.get_by_id(db, record_id)


def create_record(db, data):
    # Add application-level validation here when this feature is implemented.
    return classroom_repository.create(db, data)


def update_record(db, record_id, data):
    return classroom_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return classroom_repository.delete(db, record_id)


def update_wifi_for_all_classrooms(db, wifi_ssid):

    wifi_ssid = wifi_ssid.strip()

    if not wifi_ssid:
        raise ValueError("Wi-Fi name cannot be empty")

    return classroom_repository.update_wifi_for_all_classrooms(
        db, wifi_ssid
    )