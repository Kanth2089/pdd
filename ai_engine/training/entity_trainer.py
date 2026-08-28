import os
import json
import re

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_DIR = os.path.join(BASE_DIR, "dataset")

# We simulate a "training" step for entities by preparing optimized dictionaries
def compile_entities():
    os.makedirs(DATASET_DIR, exist_ok=True)
    
    # 1. Dictionary mappings for known entities
    entities = {
        "SUBJECT": {
            "maths": "Mathematics",
            "mathematics": "Mathematics",
            "physics": "Physics",
            "chemistry": "Chemistry",
            "computer science": "Computer Science",
            "cs": "Computer Science",
            "biology": "Biology",
            "history": "History",
            "geography": "Geography",
            "english": "English",
            "dbms": "DBMS",
            "database": "DBMS",
            "operating systems": "Operating Systems",
            "os": "Operating Systems",
            "networking": "Computer Networks",
            "computer networks": "Computer Networks",
            "ai": "Artificial Intelligence",
            "artificial intelligence": "Artificial Intelligence",
            "machine learning": "Machine Learning",
            "ml": "Machine Learning",
            "reasoning": "Reasoning",
            "aptitude": "Aptitude",
            "general knowledge": "General Knowledge",
            "gk": "General Knowledge"
        },
        "EXAM": {
            "police si": "Police SI",
            "si": "Police SI",
            "groups": "Groups",
            "banking": "Banking",
            "bank": "Banking",
            "railway": "Railway",
            "rrb": "Railway",
            "upsc": "UPSC",
            "ssc": "SSC"
        },
        "DIFFICULTY": {
            "easy": "Easy",
            "simple": "Easy",
            "medium": "Medium",
            "moderate": "Medium",
            "hard": "Hard",
            "difficult": "Hard",
            "tough": "Hard"
        }
    }
    
    # 2. Regex patterns for dynamic entities (Time, Numbers)
    regex_patterns = {
        "TIME": [
            r"\b(today|tomorrow|yesterday)\b",
            r"\b(next week|next month|this weekend)\b",
            r"\b(\d{1,2}\s*(?:am|pm))\b"
        ],
        "NUMBER": [
            r"\b(\d+)\b"
        ]
    }
    
    entity_data = {
        "dictionaries": entities,
        "regex": regex_patterns
    }
    
    entities_path = os.path.join(DATASET_DIR, "entities.json")
    with open(entities_path, "w", encoding='utf-8') as f:
        json.dump(entity_data, f, indent=4)
        
    print(f"Compiled {sum(len(v) for v in entities.values())} dictionary rules and {sum(len(v) for v in regex_patterns.values())} regex patterns.")
    print(f"Saved entity configuration to {entities_path}")

if __name__ == "__main__":
    compile_entities()
