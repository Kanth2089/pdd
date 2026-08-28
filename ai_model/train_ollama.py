import os
import json
import subprocess
import sys

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATASET_PATH = os.path.join(BASE_DIR, "dataset", "questions.json")
MODELFILE_PATH = os.path.join(BASE_DIR, "Modelfile")
STATUS_FILE = os.path.join(BASE_DIR, "training_status.json")

# You can change this to any other Ollama model (e.g., phi3, mistral, llama3.1)
BASE_MODEL = "llama3.1"
CUSTOM_MODEL_NAME = "studyapp-ai"

def update_status(status, progress=0, message=""):
    with open(STATUS_FILE, "w") as f:
        json.dump({"status": status, "progress": progress, "message": message}, f)
    print(f"[{progress}%] {status}: {message}")

def generate_modelfile(dataset):
    update_status("Training", 20, "Generating Modelfile from dataset context...")
    
    # We will use the dataset to build a system prompt and a few-shot example context.
    # This acts as our "fine-tuning" for Ollama by heavily conditioning the model.
    
    system_prompt = """You are an expert AI tutor and question generator for an educational platform.
Your objective is to generate high-quality multiple choice questions based on the user's requested Subject, Topic, Difficulty, and Category.
You must strictly return ONLY a JSON array of question objects, and no other conversational text.

Required JSON structure for each question:
{
  "question": "The question text",
  "option_a": "First option",
  "option_b": "Second option",
  "option_c": "Third option",
  "option_d": "Fourth option",
  "correct_answer": "A, B, C, or D",
  "explanation": "Detailed explanation of the correct answer",
  "difficulty": "Easy, Medium, or Hard",
  "category": "Category string",
  "subject": "Subject string",
  "topic": "Topic string"
}

Ensure the questions are accurate, challenging, and strictly follow the JSON structure.
"""

    # Add a couple of examples from the dataset to guide the model
    examples = ""
    if len(dataset) > 0:
        examples += "Here are some examples of the quality and format expected:\n"
        for idx, item in enumerate(dataset[:3]): # Use top 3 as few-shot examples
            examples += f"Example {idx + 1}:\n"
            examples += json.dumps(item, indent=2) + "\n\n"

    modelfile_content = f"""FROM {BASE_MODEL}
PARAMETER temperature 0.7
PARAMETER num_ctx 4096
SYSTEM \"\"\"
{system_prompt}
{examples}
\"\"\"
"""
    
    with open(MODELFILE_PATH, "w", encoding='utf-8') as f:
        f.write(modelfile_content)
        
    update_status("Training", 50, f"Modelfile created successfully at {MODELFILE_PATH}")

def build_ollama_model():
    update_status("Training", 60, f"Building Ollama model '{CUSTOM_MODEL_NAME}' (this may take a while)...")
    try:
        # Check if ollama is installed
        subprocess.run(["ollama", "--version"], check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    except FileNotFoundError:
        update_status("Failed", 0, "Ollama is not installed or not in PATH. Please install from ollama.com.")
        sys.exit(1)
        
    try:
        # Run ollama create
        process = subprocess.Popen(["ollama", "create", CUSTOM_MODEL_NAME, "-f", MODELFILE_PATH], 
                                   stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        
        for line in process.stdout:
            print(line.strip())
            
        process.wait()
        
        if process.returncode == 0:
            update_status("Completed", 100, f"Model '{CUSTOM_MODEL_NAME}' created successfully!")
        else:
            stderr = process.stderr.read()
            update_status("Failed", 0, f"Failed to create model: {stderr}")
    except Exception as e:
        update_status("Failed", 0, f"Error building Ollama model: {str(e)}")

def main():
    print("Starting Ollama custom model builder...")
    update_status("Training", 10, "Loading dataset...")
    
    if not os.path.exists(DATASET_PATH):
        print(f"Dataset not found at {DATASET_PATH}")
        update_status("Failed", 0, f"Dataset not found at {DATASET_PATH}")
        sys.exit(1)
        
    try:
        with open(DATASET_PATH, 'r', encoding='utf-8') as f:
            dataset = json.load(f)
    except Exception as e:
        print(f"Error loading dataset: {e}")
        update_status("Failed", 0, f"JSON Parse Error: {str(e)}")
        sys.exit(1)
        
    generate_modelfile(dataset)
    build_ollama_model()

if __name__ == "__main__":
    main()
