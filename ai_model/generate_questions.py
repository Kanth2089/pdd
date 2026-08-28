import os
import json
import re
import random
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List
import urllib.request
import urllib.error

app = FastAPI(title="AI Question Generation Service")

# Enable CORS for frontend requests
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATASET_PATH = os.path.join(BASE_DIR, "dataset", "questions.json")
MODEL_DIR = os.path.join(BASE_DIR, "model")
TOKENIZER_DIR = os.path.join(BASE_DIR, "tokenizer")

# Global variables to store loaded dataset and model
local_dataset = []
model = None
tokenizer = None

def load_data_and_model():
    global local_dataset
    # 1. Load dataset (used for fallback if Ollama fails)
    if os.path.exists(DATASET_PATH):
        try:
            with open(DATASET_PATH, 'r', encoding='utf-8') as f:
                local_dataset = json.load(f)
            print(f"Loaded {len(local_dataset)} questions from local dataset.")
        except Exception as e:
            print(f"Error loading dataset: {e}")
            local_dataset = []
            
# Load when starting server
load_data_and_model()

class GenerateRequest(BaseModel):
    category: Optional[str] = ""
    subject: Optional[str] = ""
    topic: Optional[str] = ""
    difficulty: Optional[str] = ""
    count: Optional[int] = 5
    message: Optional[str] = ""
    offset: Optional[int] = 0

class QuestionResponse(BaseModel):
    question: str
    option_a: str
    option_b: str
    option_c: str
    option_d: str
    correct_answer: str
    explanation: str
    difficulty: str
    category: str
    subject: str
    topic: str

class GenerateResponse(BaseModel):
    success: bool
    chat_response: str
    questions: List[QuestionResponse]

def parse_conversational_message(message: str):
    """
    Extracts category, subject, topic, difficulty, and count from natural language messages.
    """
    msg_lower = message.lower()
    
    # 1. Extract count
    count = 10  # default
    count_match = re.search(r'\b(\d+)\s*(questions?|mcqs?|items?|problems?|more)\b', msg_lower)
    if count_match:
        count = int(count_match.group(1))
    else:
        # Check written numbers or general numeric
        if "five" in msg_lower:
            count = 5
        elif "ten" in msg_lower:
            count = 10
        elif "twenty" in msg_lower:
            count = 20
        elif "fifty" in msg_lower:
            count = 50
        elif "hundred" in msg_lower:
            count = 100
        else:
            num_match = re.search(r'\b(\d+)\b', msg_lower)
            if num_match:
                val = int(num_match.group(1))
                if val >= 2 and val <= 10000:
                    count = val

    # 2. Extract difficulty
    difficulty = ""
    if "easy" in msg_lower:
        difficulty = "Easy"
    elif "medium" in msg_lower or "moderate" in msg_lower:
        difficulty = "Medium"
    elif "hard" in msg_lower or "difficult" in msg_lower:
        difficulty = "Hard"

    # 3. Extract Category
    category = ""
    if "school" in msg_lower:
        category = "School"
    elif "college" in msg_lower:
        category = "College"
    elif "competitive" in msg_lower:
        category = "Competitive Exams"

    # 4. Extract Subject and Topic
    subject = ""
    topic = ""
    
    # Check College subjects
    college_subjects = [
        "computer science", "cloud computing", "artificial intelligence", "data science", 
        "operating systems", "computer networks", "dbms", "database", "cyber security", 
        "cryptography", "iot", "software engineering"
    ]
    for sub in college_subjects:
        if sub in msg_lower:
            # Map standard casing
            casing_map = {
                "computer science": "Computer Science",
                "cloud computing": "Cloud Computing",
                "artificial intelligence": "Artificial Intelligence",
                "data science": "Data Science",
                "operating systems": "Operating Systems",
                "computer networks": "Computer Networks",
                "dbms": "DBMS",
                "database": "DBMS",
                "cyber security": "Cyber Security",
                "cryptography": "Cryptography",
                "iot": "IoT",
                "software engineering": "Software Engineering"
            }
            subject = casing_map[sub]
            category = "College"
            break

    # Check Competitive subjects
    comp_subjects = {
        "police": "Police / SI",
        "si": "Police / SI",
        "railway": "Railway",
        "banking": "Banking",
        "upsc": "UPSC",
        "ssc": "SSC",
        "state government": "State Government Groups",
        "groups": "State Government Groups"
    }
    for sub_k, sub_v in comp_subjects.items():
        if sub_k in msg_lower:
            subject = sub_v
            category = "Competitive Exams"
            break

    # Check Topics keywords
    topics_keywords = {
        "osi model": "OSI Model",
        "osi": "OSI Model",
        "basics": "Operating System Basics",
        "basics of os": "Operating System Basics",
        "sql": "SQL Basics",
        "sql basics": "SQL Basics",
        "history": "Indian History",
        "indian history": "Indian History",
        "polity": "Indian Polity",
        "indian polity": "Indian Polity",
        "general science": "General Science",
        "science": "General Science",
        "algebra": "Algebra"
    }
    for tk, tv in topics_keywords.items():
        if tk in msg_lower:
            topic = tv
            break

    return category, subject, topic, difficulty, count

def validate_question(q, req_category, req_subject, req_topic):
    """
    Validate the fields of a question.
    """
    if not q or not isinstance(q, dict):
        return False
    if not q.get("question") or not q.get("option_a") or not q.get("option_b") or not q.get("option_c") or not q.get("option_d"):
        return False
    ans = str(q.get("correct_answer")).strip().upper()
    if ans not in ["A", "B", "C", "D"]:
        return False
    # Validate category, subject, topic alignment (if requested parameters are supplied)
    if req_category and q.get("category", "").lower() != req_category.lower():
        # Adjust category to match
        q["category"] = req_category
    if req_subject and q.get("subject", "").lower() != req_subject.lower():
        # Adjust subject to match
        q["subject"] = req_subject
    if req_topic and q.get("topic", "").lower() != req_topic.lower():
        # Adjust topic to match
        q["topic"] = req_topic
    return True

@app.post("/generate", response_model=GenerateResponse)
def generate_questions(request: GenerateRequest):
    category = request.category
    subject = request.subject
    topic = request.topic
    difficulty = request.difficulty
    count = request.count
    chat_response = ""

    # Parse conversational inputs
    if request.message:
        extracted_cat, extracted_sub, extracted_top, extracted_diff, extracted_count = parse_conversational_message(request.message)
        
        # Merge parsed parameters (only overwrite if not empty)
        if extracted_cat: category = extracted_cat
        if extracted_sub: subject = extracted_sub
        if extracted_top: topic = extracted_top
        if extracted_diff: difficulty = extracted_diff
        # Do not override count with extracted_count, as PHP backend handles batching
        # if extracted_count: count = extracted_count

        # Build chatbot confirmation message
        chat_response = f"Sure! I will generate {count} {difficulty or 'standard'} questions"
        if subject:
            chat_response += f" on {subject}"
        if topic:
            chat_response += f" ({topic})"
        if category:
            chat_response += f" for {category}"
        chat_response += "."
    else:
        chat_response = f"Generating {count} questions based on your selection."

    OLLAMA_API_URL = "http://localhost:11434/api/generate"
    OLLAMA_MODEL = "studyapp-ai"
    
    prompt = f"Generate exactly {count} multiple choice questions."
    if category: prompt += f" Category: {category}."
    if subject: prompt += f" Subject: {subject}."
    if topic: prompt += f" Topic: {topic}."
    if difficulty: prompt += f" Difficulty: {difficulty}."
    prompt += " Return strictly a JSON array of question objects matching the required schema."
    
    final_questions = []
    
    try:
        req_body = json.dumps({
            "model": OLLAMA_MODEL,
            "prompt": prompt,
            "stream": False,
            "format": "json"
        }).encode('utf-8')
        
        req = urllib.request.Request(OLLAMA_API_URL, data=req_body, headers={'Content-Type': 'application/json'})
        with urllib.request.urlopen(req) as response:
            res_body = response.read()
            res_json = json.loads(res_body)
            ollama_response = res_json.get("response", "[]")
            
            # Parse the returned JSON array
            generated_data = json.loads(ollama_response)
            if isinstance(generated_data, list):
                final_questions = generated_data
            else:
                print("Ollama returned non-array JSON, attempting to wrap.")
                final_questions = [generated_data]
                
    except Exception as e:
        print(f"Error communicating with Ollama: {e}")
        # Fallback to local dataset
        print("Falling back to local dataset...")
        matched_questions = []
        for q in local_dataset:
            match_cat = not category or q.get("category", "").lower() == category.lower()
            match_sub = not subject or q.get("subject", "").lower() == subject.lower()
            match_top = not topic or q.get("topic", "").lower() == topic.lower()
            match_diff = not difficulty or q.get("difficulty", "").lower() == difficulty.lower()
            if match_cat and match_sub and match_top and match_diff:
                matched_questions.append(q)
                
        if not matched_questions:
            matched_questions = local_dataset.copy()
            
        offset = request.offset or 0
        used_questions = set()
        for i in range(count):
            base_q = matched_questions[(i + offset) % len(matched_questions)] if matched_questions else None
            if not base_q: continue
            q_copy = base_q.copy()
            
            if difficulty: q_copy["difficulty"] = difficulty
            if category: q_copy["category"] = category
            if subject: q_copy["subject"] = subject
            if topic: q_copy["topic"] = topic
            
            final_questions.append(q_copy)

    if not final_questions:
        raise HTTPException(status_code=404, detail="No questions could be generated or matched.")

    return GenerateResponse(
        success=True,
        chat_response=chat_response,
        questions=final_questions
    )

@app.get("/reload")
def reload_data():
    load_data_and_model()
    return {"status": "success", "message": "Dataset and model reloaded."}
