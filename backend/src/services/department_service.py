"""
Service functions for Department.

Services are called by API routes. They provide a place for application
rules/validation and call the repository for database operations.
"""

from repositories import department_repository


def get_all_records(db):
    return department_repository.get_all(db)


def get_record_by_id(db, record_id):
    return department_repository.get_by_id(db, record_id)


def create_record(db, data):
    # Add application-level validation here when this feature is implemented.
    return department_repository.create(db, data)


def update_record(db, record_id, data):
    return department_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return department_repository.delete(db, record_id)
