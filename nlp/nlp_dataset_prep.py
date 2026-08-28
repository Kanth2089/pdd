import os
import csv
import random

def generate_intents_dataset(output_path, num_samples=25000):
    print(f"Generating Intents Dataset with ~{num_samples} samples...")
    
    intents_data = []
    
    # ─── TEMPLATES ───
    templates = {
        "greeting": [
            "hello", "hi", "hey", "good morning", "good evening", "hi there", "namaste", "hello bot", "heya", "yo", "wassup",
            "hello assistant", "good afternoon"
        ],
        "goodbye": [
            "bye", "goodbye", "see you", "catch you later", "bye bot", "exit", "quit", "leave", "cya"
        ],
        "thanks": [
            "thank you", "thanks", "thanks a lot", "thank you very much", "appreciate it", "good job", "awesome thanks"
        ],
        "help": [
            "help", "i need help", "can you help me", "what can you do", "how to use this", "guide me", "help me out"
        ],
        "generate_questions": [
            "give me {num} {exam} questions",
            "generate {num} {subject} questions for {exam}",
            "i need {num} {diff} questions on {subject}",
            "ask me {num} questions",
            "give {num} {exam} qns",
            "{num} {subject} questions please",
            "can you provide {num} {exam} questions",
            "give me {exam} {subject} questions",
            "{num} questions ivvu", # Telugu
            "{num} ప్రశ్నలు ఇవ్వండి", # Telugu
            "{num} கேள்விகள் கொடு", # Tamil
            "{num} प्रश्न दीजिए" # Hindi
        ],
        "generate_more_questions": [
            "give me more", "generate {num} more", "more questions", "i want {num} more", "more please", 
            "give {num} more like this", "next {num} questions", "another {num}", "continue", "give me more questions"
        ],
        "explain_answer": [
            "explain answer {num}", "why is option A correct", "explain question {num}", "i don't understand question {num}",
            "give me explanation for this", "clarify answer {num}"
        ],
        "explain_concept": [
            "what is {concept}", "explain {concept}", "tell me about {concept}", "define {concept}", "describe {concept}"
        ],
        "study_plan": [
            "create a study plan for {exam}", "how to prepare for {exam}", "give me a study plan", "make a plan for me",
            "i need a revision plan for {exam}", "study strategy for {exam}"
        ],
        "study_timetable": [
            "show my timetable", "open timetable", "what is my schedule today", "show me today's timetable",
            "view timetable", "timetable check"
        ],
        "create_timetable": [
            "create timetable", "make a timetable for me", "set up my schedule", "plan my day"
        ],
        "books": [
            "what books are good for {exam}", "suggest books for {subject}", "best books for {exam}", "open books", "show study material"
        ],
        "mock_test": [
            "start mock test", "take a mock test", "i want to give a test", "open mock test for {exam}"
        ],
        "show_progress": [
            "show my progress", "how am i doing", "what is my score", "progress report", "show my results"
        ],
        "app_navigation": [
            "open {exam} exam", "go to {exam}", "open my profile", "go to settings", "navigate to books"
        ]
    }
    
    # ─── VOCABULARY ───
    exams = ["Police", "Police SI", "Police Constable", "Railway", "Banking", "Groups", "Group 1", "Group 2", "UPSC", "SSC", "Competitive Exam", "RRB", "IBPS", "SBI PO"]
    subjects = ["General Knowledge", "General Science", "Indian History", "Indian Geography", "Indian Polity", "Indian Constitution", "Indian Economy", "Current Affairs", "Reasoning", "Quantitative Aptitude", "English", "Computer Knowledge", "Mathematics", "Aptitude"]
    difficulties = ["easy", "medium", "hard", "very hard", "difficult", "tough", "simple"]
    concepts = ["Article 14", "Fundamental Rights", "Newton's Laws", "GDP", "Photosynthesis", "Indus Valley Civilization", "Mughal Empire"]
    numbers = ["5", "10", "20", "25", "30", "50", "100", "200", "500"]
    
    # Generate variations
    total_generated = 0
    
    while total_generated < num_samples:
        intent = random.choice(list(templates.keys()))
        template = random.choice(templates[intent])
        
        # Fill placeholders
        text = template
        if "{num}" in text:
            text = text.replace("{num}", random.choice(numbers))
        if "{exam}" in text:
            text = text.replace("{exam}", random.choice(exams))
        if "{subject}" in text:
            text = text.replace("{subject}", random.choice(subjects))
        if "{diff}" in text:
            text = text.replace("{diff}", random.choice(difficulties))
        if "{concept}" in text:
            text = text.replace("{concept}", random.choice(concepts))
            
        # Add random noise (typos/lower/upper)
        rand = random.random()
        if rand < 0.2:
            text = text.lower()
        elif rand < 0.3:
            text = text.upper()
        elif rand < 0.4:
            # simple typo simulation
            if len(text) > 10:
                idx = random.randint(0, len(text)-2)
                text = text[:idx] + text[idx+1] + text[idx] + text[idx+2:]
                
        intents_data.append((text, intent))
        total_generated += 1

    # Add single subject / exam utterances representing intents directly
    for ex in exams:
        intents_data.append((ex.lower(), "generate_questions"))
        intents_data.append((ex, "generate_questions"))
    
    for sub in subjects:
        intents_data.append((sub.lower(), "generate_questions"))
        intents_data.append((sub, "generate_questions"))
        
    random.shuffle(intents_data)
    
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, mode='w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(["text", "intent"])
        writer.writerows(intents_data)
        
    print(f"Generated {len(intents_data)} intent samples successfully at {output_path}.")

if __name__ == "__main__":
    base_dir = os.path.dirname(os.path.abspath(__file__))
    dataset_dir = os.path.join(base_dir, "dataset")
    generate_intents_dataset(os.path.join(dataset_dir, "intents.csv"), num_samples=25000)
