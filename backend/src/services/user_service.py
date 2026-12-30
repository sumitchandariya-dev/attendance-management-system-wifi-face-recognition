"""
Service functions for User.

Services are called by API routes. They provide a place for application
rules/validation and call the repository for database operations.
"""

from repositories import user_repository
from pwdlib import PasswordHash

password_hash = PasswordHash.recommended()


def get_all_records(db):
    return user_repository.get_all(db)


def get_record_by_id(db, record_id):
    return user_repository.get_by_id(db, record_id)


def create_record(db, data):
    # Add application-level validation here when this feature is implemented.
    data = dict(data)
    raw_password = data.get("password")
    if not raw_password:
        raise ValueError("Password is required")
    if not str(raw_password).startswith("$argon2id$"):
        data["password"] = password_hash.hash(str(raw_password))
    return user_repository.create(db, data)


def update_record(db, record_id, data):
    data = dict(data)
    if "password" in data:
        raw_password = data["password"]
        if not raw_password:
            data.pop("password")
        elif not str(raw_password).startswith("$argon2id$"):
            data["password"] = password_hash.hash(str(raw_password))
    return user_repository.update(db, record_id, data)


def delete_record(db, record_id):
    return user_repository.delete(db, record_id)
