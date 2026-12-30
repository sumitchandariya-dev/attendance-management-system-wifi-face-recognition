
from sqlalchemy import text
from database import engine

try:
    # Open a connection and execute a simple SQL query.
    with engine.connect() as connection:
        result = connection.execute(text("SELECT DATABASE()"))
        database_name = result.scalar()

        print("Database connected successfully!")
        print("Current database:", database_name)

except Exception as error:
    print("Database connection failed.")
    print("Error:", error)
