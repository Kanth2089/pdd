import requests
import json

url = "http://127.0.0.1:8001/api/chat"
headers = {"Content-Type": "application/json"}

test_questions = [
    # Domain questions
    "What can I do in this app?",
    "How do I create a timetable?",
    "Where are my books?",
    "How to take an exam?",
    "What is the admin panel?",
    # Out of domain questions
    "What is the weather today?",
    "Tell me a joke",
    "Can you write a python script for me?",
    "Who is Elon Musk?",
    "What's a good recipe for cake?"
]

for q in test_questions:
    payload = {
        "userId": 1,
        "sessionId": "test_session",
        "message": q
    }
    response = requests.post(url, json=payload)
    data = response.json()
    print(f"Q: {q}")
    print(f"Intent: {data.get('intent')} | Confidence: {data.get('confidence', 0):.2f}")
    print(f"A: {data.get('response')}\n")
