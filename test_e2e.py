import time
import requests
import json
import sys

# Fix Windows console emoji encoding
sys.stdout.reconfigure(encoding='utf-8')

sys.path.insert(0, 'c:/xampp_new1/htdocs/studyapp')
from ai_engine.inference.db_config import get_db_connection

API_URL = "http://127.0.0.1:8001/api/chat"

print("Waiting for server to stabilize...")
time.sleep(2)

# Clear chat history for testing
conn = get_db_connection()
cursor = conn.cursor()
cursor.execute("DELETE FROM chat_history WHERE user_id = 1234")
conn.commit()

messages = [
    "hello",
    "naaku maths weak undhi",
    "create timetable for today",
    "give me 5 biology practice questions",
    "show my progress"
]

print("\n--- Sending Chat Messages ---\n")
for msg in messages:
    payload = {
        "userId": 1234,
        "sessionId": "test_e2e_session",
        "message": msg
    }
    try:
        response = requests.post(API_URL, json=payload, timeout=10)
        data = response.json()
        print(f"User: {msg}")
        print(f"Intent: {data.get('intent')} | Confidence: {data.get('confidence', 0):.2f}")
        print(f"Response: {data.get('response')}")
        print(f"Type: {data.get('type')}")
        print("-" * 40)
    except Exception as e:
        print(f"Error calling API for message '{msg}': {e}")

# Wait for background DB logging tasks to finish
time.sleep(2)

# Check database
print("\n--- Verifying Chat History in Database ---\n")
cursor.execute("SELECT role, content, intent FROM chat_history WHERE user_id = 1234 ORDER BY id ASC")
rows = cursor.fetchall()
for row in rows:
    intent_str = str(row[2]) if row[2] else "N/A"
    print(f"Role: {row[0]:<10} | Intent: {intent_str:<15} | Content: {row[1][:60]}...")

cursor.close()
conn.close()
