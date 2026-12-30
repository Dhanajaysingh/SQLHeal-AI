
import pyodbc
from app.config import DB_SERVER, DB_NAME, DB_DRIVER, DB_TRUSTED_CONNECTION

#DRIVER = f"{{{DB_DRIVER}}}"  # Use triple braces to escape curly braces in f-string
CONNECTION_STRING = (
    f"DRIVER={DB_DRIVER};"
    f"SERVER={DB_SERVER};"
    f"DATABASE={DB_NAME};"
    f"Trusted_Connection={DB_TRUSTED_CONNECTION};"
    "Encrypt=yes;"
    "TrustServerCertificate=yes;"
)


def get_db_connection():
    """
    Establishes a connection to the SQL Server database using pyodbc.

    Returns:
        pyodbc.Connection: A connection object to the SQL Server database.
    """
    connection = pyodbc.connect(CONNECTION_STRING, timeout=5)  # Set a timeout of 5 seconds for the connection attempt
    return connection
