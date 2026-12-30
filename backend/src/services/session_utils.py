from datetime import datetime


def require_active_session(db, session):
    """Validate session status and enforce its end_time on every attendance step."""
    now = datetime.now()
    if session is None:
        raise ValueError("Lecture session not found")

    if session.status != "ACTIVE":
        raise ValueError("Lecture session is not active")

    if session.end_time <= now:
        session.status = "EXPIRED"
        session.closed_at = now
        db.commit()
        raise ValueError("Lecture session has expired")

    return session
