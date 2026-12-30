"""Shared helpers used by route modules."""

from sqlalchemy.inspection import inspect


def to_dict(record):
    """Convert a SQLAlchemy model object to a dictionary.

    The password column is deliberately excluded from API responses.
    """
    if record is None:
        return None

    data = {}
    for column in inspect(record).mapper.column_attrs:
        if column.key == "password":
            continue
        data[column.key] = getattr(record, column.key)

    return data


def to_list(records):
    return [to_dict(record) for record in records]
