
import os
from dotenv import load_dotenv

# Read variables from the .env file.
# Example: DB_HOST=localhost becomes available to Python.
load_dotenv()

# Read the MySQL configuration.
# The value after "or" is used if the variable is missing.
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = int(os.getenv("DB_PORT", "3306"))
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
DB_NAME = os.getenv("DB_NAME", "attendance_management_db")

# Example:
# print(DB_HOST)  -> localhost
# print(DB_PORT)  -> 3306
