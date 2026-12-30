"""
Service functions for UserRole.

Services are called by API routes. They provide a place for application
rules/validation and call the repository for database operations.
"""

from repositories import user_role_repository


def get_all_records(db):
    return user_role_repository.get_all(db)


def get_record_by_id(db, record_id):
    return user_role_repository.get_by_id(db, record_id)


def create_record(db, data):
    # Add application-level validation here when this feature is implemented.
    return user_role_repository.create(db, data)


def update_record(db, record_id, data):
    return user_role_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return user_role_repository.delete(db, record_id)
