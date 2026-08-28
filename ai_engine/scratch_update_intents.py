import json
import os

BASE_DIR = r"c:\xampp_new1\htdocs\studyapp\ai_engine\dataset"
INTENTS_PATH = os.path.join(BASE_DIR, "intents.json")

new_intents = [
    {
        "intent": "APP_HELP",
        "patterns": [
            "How do I create a timetable?",
            "How can I add a subject?",
            "How do I use books?",
            "How do I take an exam?",
            "How to use this app?",
            "app features enti?",
            "help me with this app"
        ]
    },
    {
        "intent": "POLICE_EXAM",
        "patterns": [
            "Give me Police SI questions",
            "Police constable syllabus",
            "Police exam reasoning questions",
            "naaku police questions kavali",
            "police exam preparation ela cheyali?"
        ]
    },
    {
        "intent": "UPSC_EXAM",
        "patterns": [
            "Give me UPSC questions",
            "UPSC polity questions",
            "UPSC preparation",
            "civil services questions"
        ]
    },
    {
        "intent": "BANKING_EXAM",
        "patterns": [
            "Give me banking aptitude questions",
            "Banking exam preparation",
            "bank po questions",
            "ibps questions"
        ]
    },
    {
        "intent": "RAILWAY_EXAM",
        "patterns": [
            "Give me railway questions",
            "Railway exam reasoning",
            "rrb questions"
        ]
    },
    {
        "intent": "SSC_EXAM",
        "patterns": [
            "Give me SSC questions",
            "ssc cgl questions",
            "ssc exam prep"
        ]
    },
    {
        "intent": "GROUPS_EXAM",
        "patterns": [
            "Give me Groups exam questions",
            "groups preparation",
            "group 1 questions",
            "group 2 questions"
        ]
    },
    {
        "intent": "GENERAL_KNOWLEDGE",
        "patterns": [
            "Give me GK questions for competitive exams",
            "gk questions",
            "general knowledge MCQs"
        ]
    },
    {
        "intent": "POLITY",
        "patterns": [
            "Give me Indian polity MCQs",
            "polity questions",
            "indian constitution questions"
        ]
    },
    {
        "intent": "HISTORY",
        "patterns": [
            "Give me Indian history questions",
            "history MCQs",
            "modern history questions"
        ]
    },
    {
        "intent": "GEOGRAPHY",
        "patterns": [
            "Give me Indian geography MCQs",
            "geography questions",
            "world geography MCQs",
            "please explain some points about indian geography",
            "explain geography points"
        ]
    },
    {
        "intent": "ECONOMY",
        "patterns": [
            "Give me Indian economy questions",
            "economy MCQs",
            "indian economy bits"
        ]
    },
    {
        "intent": "SCIENCE",
        "patterns": [
            "Give me science MCQs",
            "general science questions",
            "physics chemistry biology questions"
        ]
    },
    {
        "intent": "REASONING",
        "patterns": [
            "Give me reasoning questions",
            "logical reasoning MCQs",
            "analytical reasoning"
        ]
    },
    {
        "intent": "QUANTITATIVE_APTITUDE",
        "patterns": [
            "Give me aptitude questions",
            "maths questions",
            "quantitative aptitude MCQs",
            "arithmetic questions"
        ]
    },
    {
        "intent": "ENGLISH",
        "patterns": [
            "Give me English grammar questions",
            "english vocabulary questions",
            "general english MCQs"
        ]
    },
    {
        "intent": "CURRENT_AFFAIRS",
        "patterns": [
            "Give me current affairs questions",
            "daily current affairs",
            "recent current affairs MCQs"
        ]
    },
    {
        "intent": "BOOK_SEARCH",
        "patterns": [
            "Show me Police books",
            "Which UPSC books are available?",
            "Show Banking books",
            "police books",
            "police exam books",
            "show police books",
            "police preparation books",
            "naaku police books kavali",
            "police ki sambandhinchina books chupinchu",
            "upsc books",
            "UPSC preparation books",
            "show UPSC books",
            "civil services books",
            "naaku UPSC books kavali",
            "UPSC books unnaya?"
        ]
    },
    {
        "intent": "FACTUAL_QUESTION",
        "patterns": [
            "What is the capital of Telangana?",
            "What is the capital of India?",
            "capital of India",
            "Telangana capital enti?",
            "India lo enni states unnayi?",
            "How many states are there in India?",
            "Which is the longest river in India?",
            "Who wrote the Indian Constitution?",
            "What is the national animal of India?",
            "Where is the Himalayas located?"
        ]
    },
    {
        "intent": "OUT_OF_SCOPE",
        "patterns": [
            "Write Python code",
            "Tell me a movie story",
            "Who is Cristiano Ronaldo?",
            "How to cook biryani?",
            "What is Java?",
            "Tell me a joke",
            "Who is Ronaldo?",
            "Write a Python program",
            "Tell me a joke",
            "Give me a recipe",
            "What is today's weather?",
            "Write me a romantic story."
        ]
    },
    {
        "intent": "greeting",
        "patterns": [
            "hello", "hi", "hey", "good morning", "good evening", "good afternoon",
            "howdy", "greetings", "namaste", "vanakkam", "hai"
        ]
    }
]

with open(INTENTS_PATH, 'w', encoding='utf-8') as f:
    json.dump({"intents": new_intents}, f, indent=4)

print("Updated intents.json successfully.")
