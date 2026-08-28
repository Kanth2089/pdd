import os
import sys

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
if BASE_DIR not in sys.path:
    sys.path.insert(0, BASE_DIR)

from inference.response_engine import ResponseEngine
from inference.db_config import get_db_connection

def test_strict_nlp():
    db = get_db_connection()
    engine = ResponseEngine(db)

    test_cases = [
        "How do I create a timetable?",
        "Timetable ela create cheyali?",
        "Where can I find books?",
        "How can admin add a book?",
        "How do I change my profile name?",
        "How many questions are available?",
        "What is the capital of India?",
        "Who is Virat Kohli?",
        "Write Java code.",
        "Tell me today's weather.",
        "What is machine learning?",
        "How does the AI chatbot in this app work?"
    ]

    print("====================================")
    print("      STRICT NLP TEST SUITE         ")
    print("====================================")

    for q in test_cases:
        res = engine.process_message(1, "test_session", q)
        print(f"\nQ: {q}")
        print(f"INTENT: {res.get('intent')}")
        print(f"CONFIDENCE: {res.get('confidence')}")
        print(f"A: {res.get('response')}")

if __name__ == "__main__":
    test_strict_nlp()
