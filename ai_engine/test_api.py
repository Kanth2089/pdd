import requests
import json

URL = "http://127.0.0.1:8001/api/chat"

test_cases = [
    "hello",
    "what can you do?",
    "hello helloplease give time tble foe maths subject",
    "hi give practice questions of ai",
    "make it harder",
    "give more questions",
    "give AI questions",
    "AI questions ivvu",
    "give 50 AI questions",
    "give 100 maths questions",
    "give questions on DBMS",
    "please give timetable for maths",
    "make the timetable for tomorrow",
    "make timetable for mathematics",
    "maths timetable ivvu",
    "naku maths timetable kavali",
    "what should I study today?",
    "what should I study tomorrow?",
    "show my progress",
    "how am I doing?",
    "show my books",
    "open books",
    "open timetable",
    "open exams",
    "start timer",
    "my maths is weak",
    "I have exam next week",
    "give me revision plan"
]

def test_api():
    print(f"Testing API at {URL}...\n")
    session = "test_session_123"
    
    for tc in test_cases:
        payload = {
            "userId": 1,
            "sessionId": session,
            "message": tc
        }
        try:
            resp = requests.post(URL, json=payload)
            data = resp.json()
            intent = data.get("intent")
            response = data.get("response", "")
            print(f"User: {tc}")
            print(f"Intent: {intent}")
            print(f"Response: {response}\n")
            print("-" * 50)
        except Exception as e:
            print(f"Error testing '{tc}': {e}")

if __name__ == "__main__":
    test_api()
