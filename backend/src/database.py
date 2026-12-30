
from sqlalchemy import create_engine, URL
from sqlalchemy.orm import sessionmaker, declarative_base

from config import (
    DB_HOST,
    DB_PORT,
    DB_USER,
    DB_PASSWORD,
    DB_NAME,
)

# Build the MySQL connection URL safely.
# URL.create handles special characters in your password.
DATABASE_URL = URL.create(
    drivername="mysql+pymysql",
    username=DB_USER,
    password=DB_PASSWORD,
    host=DB_HOST,
    port=DB_PORT,
    database=DB_NAME,
)

# Create the database engine.
# It manages connections between Python and MySQL.
engine = create_engine(
    DATABASE_URL,
    pool_pre_ping=True,  # Check a connection before using it.
)

# Create database sessions.
# A session lets us execute database operations.
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

# Base class for future SQLAlchemy models.
# Example: Student, Teacher, Attendance.
Base = declarative_base()


# Give an API endpoint a database session when needed.
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        # Always close the session after the request.
        db.close()
