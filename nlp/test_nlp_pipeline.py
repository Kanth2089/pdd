import os
from response_engine import ResponseEngine

def test_pipeline():
    print("\n--- Starting NLP Pipeline End-to-End Tests ---\n")
    base_dir = os.path.dirname(os.path.abspath(__file__))
    models_dir = os.path.join(base_dir, "models")
    
    engine = ResponseEngine(models_dir)
    
    test_cases = [
        "Hello",
        "What is Article 14?",
        "Explain Indian Constitution.",
        "Give me 10 Police questions.",
        "Give me 50 Police SI questions.",
        "Give me 100 Indian Constitution MCQs.",
        "Give me 20 difficult reasoning questions.",
        "Give me 30 Railway questions.",
        "Give me 25 Banking questions.",
        "Give me 20 more.",
        "Explain question 5.",
        "Create a study plan for Police SI.",
        "Show my timetable.",
        "Open Police exam.",
        "Give me questions in Telugu.",
        "20 ప్రశ్నలు ఇవ్వండి.",
        "20 கேள்விகள் கொடு.",
        "Give me 100 questions and continue until all 100 are completed."
    ]
    
    user_id = 999
    session_id = "test_session_123"
    
    for prompt in test_cases:
        print(f"\nUser: {prompt}")
        response = engine.process(user_id, session_id, prompt)
        
        intent = response.get('intent')
        answer = response.get('answer', response.get('text'))
        conf = response.get('confidence', 1.0)
        
        print(f"Intent: {intent} (Conf: {conf:.2f})")
        print(f"Response: {answer}")
        
        if 'questions' in response and len(response['questions']) > 0:
            print(f"-> Generated {len(response['questions'])} questions.")
            if 'batch_mode' in response and response['batch_mode']:
                print(f"-> Batch Mode ON. Remaining: {response['total_requested'] - response['current_generated']}")
                
if __name__ == "__main__":
    test_pipeline()
