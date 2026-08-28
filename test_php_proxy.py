import requests
import json

url = "http://localhost/studyapp/api/ai_chat.php"
payload = {
    "userId": 1234,
    "sessionId": "test_session",
    "message": "give me 5 biology practice questions"
}
try:
    response = requests.post(url, json=payload, timeout=10)
    print("Status Code:", response.status_code)
    print(json.dumps(response.json(), indent=2))
except Exception as e:
    print("Error:", e)
