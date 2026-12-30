import pyodbc
from fastapi import FastAPI, HTTPException
from app.database import get_db_connection

app = FastAPI()

@app.get("/health")
async def health_check():
    return {"status": "healthy",
            "message": "The API is running smoothly."
        }

@app.get("/health/db")
def health_check_db():
    """
    Health check endpoint for the database connection.

    Returns:
        dict: A dictionary containing the status and message of the database connection.
    """
    connection = None
    cursor = None
    try:
         # Attempt to establish a database connection
        connection = get_db_connection()
        cursor = connection.cursor() 
        cursor.execute("SELECT 1") 
        result = cursor.fetchone()  # Execute a simple query to test the connection 

        if result and result[0] == 1:
            return {"status": "healthy", "message": "Database connection is healthy."}
        
        raise HTTPException(status_code=503, detail="Database connection test query failed.")   
    except pyodbc.Error as e:
        raise HTTPException(status_code=503, detail=f"Database connection failed")
    finally:
        if cursor is not None:
            cursor.close()  # Ensure the cursor is closed in case of an exception
        if connection is not None:
            connection.close()  # Ensure the connection is closed in case of an exception