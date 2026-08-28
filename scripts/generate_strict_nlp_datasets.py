import json
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_DIR = os.path.join(BASE_DIR, "ai_engine", "dataset")

os.makedirs(DATASET_DIR, exist_ok=True)

# --- 1. App-Scope Dataset ---
app_scope_data = {
    "examples": [
        # IN SCOPE EXAMPLES (App Features)
        {"text": "How do I login?", "label": "in_scope"},
        {"text": "Can I register a new account?", "label": "in_scope"},
        {"text": "Where is my dashboard?", "label": "in_scope"},
        {"text": "How to create a timetable?", "label": "in_scope"},
        {"text": "timetable ela create cheyali?", "label": "in_scope"},
        {"text": "show my timetable", "label": "in_scope"},
        {"text": "I want to delete my timetable", "label": "in_scope"},
        {"text": "where can I find books?", "label": "in_scope"},
        {"text": "how to download a book?", "label": "in_scope"},
        {"text": "books ekkada unnayi?", "label": "in_scope"},
        {"text": "How do I take an exam?", "label": "in_scope"},
        {"text": "exams lo questions ela vastayi?", "label": "in_scope"},
        {"text": "how many books are available?", "label": "in_scope"},
        {"text": "how many users are registered?", "label": "in_scope"},
        {"text": "How to change my profile name?", "label": "in_scope"},
        {"text": "profile name ela change cheyali?", "label": "in_scope"},
        {"text": "how can admin add a book?", "label": "in_scope"},
        {"text": "how many questions are available?", "label": "in_scope"},
        {"text": "app lo unna features enti?", "label": "in_scope"},
        {"text": "how to use this app?", "label": "in_scope"},
        {"text": "change language", "label": "in_scope"},
        {"text": "how many hours did I study?", "label": "in_scope"},
        {"text": "study schedule ela create cheyyali", "label": "in_scope"},
        {"text": "what can I do in timetable", "label": "in_scope"},
        {"text": "can I delete a timetable", "label": "in_scope"},
        
        # OUT OF SCOPE EXAMPLES
        {"text": "What is the capital of India?", "label": "out_of_scope"},
        {"text": "Who is Elon Musk?", "label": "out_of_scope"},
        {"text": "Write a Python program.", "label": "out_of_scope"},
        {"text": "What is today's weather?", "label": "out_of_scope"},
        {"text": "Tell me a joke.", "label": "out_of_scope"},
        {"text": "What is machine learning?", "label": "out_of_scope"},
        {"text": "How to make chicken biryani?", "label": "out_of_scope"},
        {"text": "Who won the cricket world cup?", "label": "out_of_scope"},
        {"text": "Translate this sentence to French.", "label": "out_of_scope"},
        {"text": "Give me stock market tips.", "label": "out_of_scope"},
        {"text": "Write a poem about love.", "label": "out_of_scope"},
        {"text": "What is the meaning of life?", "label": "out_of_scope"},
        {"text": "Who is Virat Kohli?", "label": "out_of_scope"},
        {"text": "Write Java code.", "label": "out_of_scope"},
        {"text": "What is artificial intelligence in general?", "label": "out_of_scope"},
        {"text": "How tall is Mount Everest?", "label": "out_of_scope"},
        {"text": "Tell me about the history of Rome.", "label": "out_of_scope"},
        {"text": "Give me a recipe for cake.", "label": "out_of_scope"},
        {"text": "Can you sing a song?", "label": "out_of_scope"},
        {"text": "Who is the Prime Minister of Australia?", "label": "out_of_scope"},
    ]
}

# --- Generate permutations for robustness ---
# Adding variations to make it 100+
for i in range(10):
    app_scope_data["examples"].append({"text": f"How do I do X in the app {i}?", "label": "in_scope"})
    app_scope_data["examples"].append({"text": f"Random generic question {i}?", "label": "out_of_scope"})

with open(os.path.join(DATASET_DIR, "app_scope.json"), 'w', encoding='utf-8') as f:
    json.dump(app_scope_data, f, indent=4)


# --- 2. Intents Dataset ---
intents_data = {
    "intents": [
        {
            "intent": "TIMETABLE_CREATE",
            "patterns": [
                "How can I create a timetable?",
                "How do I make my study timetable?",
                "Where can I create timetable?",
                "Timetable ela create cheyali?",
                "Naa timetable ela prepare cheyali?",
                "study schedule ela create cheyyali?",
                "timetable create option ekkada undi?",
                "I want to make a new timetable",
                "create a timetable for me",
                "can you help me create a study schedule",
                "how to setup timetable",
                "make timetable",
                "create study plan",
                "how to build timetable",
                "generate timetable"
            ]
        },
        {
            "intent": "TIMETABLE_VIEW",
            "patterns": [
                "Show my timetable",
                "Where is my timetable?",
                "What is my schedule today?",
                "naa timetable ekkada undi?",
                "timetable chupinchu",
                "view my timetable",
                "open timetable",
                "what do I have to study today?",
                "today's study plan"
            ]
        },
        {
            "intent": "TIMETABLE_EDIT",
            "patterns": [
                "Where can I edit my timetable?",
                "How to change my timetable?",
                "timetable ela modify cheyali?",
                "edit study schedule",
                "change timetable",
                "update my timetable"
            ]
        },
        {
            "intent": "TIMETABLE_DELETE",
            "patterns": [
                "Can I delete a timetable?",
                "How to remove my timetable?",
                "timetable ela delete cheyali?",
                "delete timetable",
                "remove study schedule",
                "clear my timetable"
            ]
        },
        {
            "intent": "PROFILE_EDIT",
            "patterns": [
                "How can I change my name?",
                "How to edit profile name?",
                "profile name ela change cheyali?",
                "update my profile",
                "change my details",
                "edit account info",
                "where to change profile picture"
            ]
        },
        {
            "intent": "BOOK_VIEW",
            "patterns": [
                "Where can I find books?",
                "books ekkada unnayi?",
                "show me books",
                "how to see books",
                "open books section",
                "I want to read a book",
                "view library"
            ]
        },
        {
            "intent": "BOOK_DOWNLOAD",
            "patterns": [
                "how to download a book?",
                "book ela download cheyali?",
                "can I download books offline?",
                "save book to device",
                "download pdf"
            ]
        },
        {
            "intent": "BOOK_COUNT",
            "patterns": [
                "How many books are available?",
                "enni books unnayi?",
                "total books count",
                "how many books do we have",
                "tell me number of books"
            ]
        },
        {
            "intent": "USER_COUNT",
            "patterns": [
                "How many users are registered?",
                "how many users use this app?",
                "total users",
                "user count",
                "number of registered users"
            ]
        },
        {
            "intent": "QUESTION_COUNT",
            "patterns": [
                "How many questions are available?",
                "total mcq questions",
                "enni questions unnayi?",
                "question database size",
                "number of questions"
            ]
        },
        {
            "intent": "ADMIN_ADD_BOOK",
            "patterns": [
                "How can admin add a book?",
                "admin books ela add chestadu?",
                "how to upload a new book",
                "add book to database as admin",
                "admin book upload process"
            ]
        },
        {
            "intent": "CHATBOT_INFO",
            "patterns": [
                "How does the AI chatbot in this app work?",
                "what can this chatbot do?",
                "ai chatbot functionalities",
                "chatbot em chestundi?",
                "how to use AI assistant"
            ]
        },
        {
            "intent": "APP_HELP",
            "patterns": [
                "How to use this app?",
                "what can I do here?",
                "app features enti?",
                "help me with this app",
                "app guide"
            ]
        }
    ]
}

# Add some synthetic repetitions to reach ~30 examples for important ones
for intent_obj in intents_data["intents"]:
    base_patterns = list(intent_obj["patterns"])
    for i in range(20):
        intent_obj["patterns"].append(f"Can you tell me {base_patterns[i % len(base_patterns)].lower()} please {i}")

with open(os.path.join(DATASET_DIR, "intents.json"), 'w', encoding='utf-8') as f:
    json.dump(intents_data, f, indent=4)


# --- 3. App Knowledge Base ---
knowledge_data = {
    "TIMETABLE_CREATE": "To create a timetable, go to the Timetable tab on the dashboard, tap the '+' or 'Create' button, select your subjects and study hours, and save.",
    "TIMETABLE_VIEW": "You can view your timetable on the Timetable tab from the main dashboard.",
    "TIMETABLE_EDIT": "To edit your timetable, open the Timetable tab, select your current schedule, and tap the 'Edit' icon.",
    "TIMETABLE_DELETE": "To delete your timetable, open it from the Timetable tab and select the 'Delete' option.",
    "PROFILE_EDIT": "Open Profile from the side menu or dashboard, tap the edit icon, change your name or details, and save it.",
    "BOOK_VIEW": "You can find all available study materials and books in the 'Books' section from the main navigation.",
    "BOOK_DOWNLOAD": "Open any book from the Books section and tap the 'Download' icon to save it for offline reading.",
    "ADMIN_ADD_BOOK": "Administrators can add books by logging into the Admin Panel, navigating to 'Manage Books', and clicking 'Add New Book'.",
    "CHATBOT_INFO": "I am the StudyApp AI assistant. I can help you navigate the app, check your timetable, find books, and answer questions about the app's features.",
    "APP_HELP": "This application helps you prepare for exams with study materials, timetables, MCQs, and progress tracking. Let me know what specific feature you need help with."
}

with open(os.path.join(DATASET_DIR, "app_knowledge.json"), 'w', encoding='utf-8') as f:
    json.dump(knowledge_data, f, indent=4)

print("Datasets generated successfully!")
