import sys
sys.path.insert(0, 'c:/xampp_new1/htdocs/studyapp')
from ai_engine.inference.db_config import get_db_connection

def drop_and_create():
    conn = get_db_connection()
    if not conn:
        print("Could not connect to DB")
        return
    
    cursor = conn.cursor()
    cursor.execute("DROP TABLE IF EXISTS chat_history")
    cursor.execute("""
        CREATE TABLE chat_history (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT,
            session_id VARCHAR(100),
            role ENUM('user', 'assistant'),
            content TEXT,
            intent VARCHAR(50),
            confidence FLOAT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    """)
    conn.commit()
    cursor.close()
    conn.close()
    print("chat_history table recreated successfully with confidence column.")

if __name__ == "__main__":
    drop_and_create()
