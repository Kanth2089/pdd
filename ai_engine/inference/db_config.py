"""
Database configuration for the StudyTime AI Engine.
Connects to the 'pdd' MySQL database via XAMPP.
"""
import mysql.connector
from mysql.connector import Error

# Database configuration — XAMPP MySQL defaults
DB_CONFIG = {
    'host': 'localhost',
    'database': 'pdd',   # Fixed: was 'studyapp', correct DB is 'pdd'
    'user': 'root',
    'password': ''
}

def get_db_connection():
    """Returns a MySQL connection to the pdd database, or None on failure."""
    try:
        connection = mysql.connector.connect(**DB_CONFIG)
        if connection.is_connected():
            return connection
    except Error as e:
        print(f"[db_config] Error connecting to MySQL: {e}")
    return None
