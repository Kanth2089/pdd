import os
import json
from flask import Flask, request, jsonify
from response_engine import ResponseEngine
import subprocess

app = Flask(__name__)

base_dir = os.path.dirname(os.path.abspath(__file__))
models_dir = os.path.join(base_dir, "models")
engine = ResponseEngine(models_dir)

@app.route('/health', methods=['GET'])
def health():
    return jsonify({
        "status": "ok" if engine.model_loaded else "error",
        "message": "Model loaded" if engine.model_loaded else "Model missing"
    })

@app.route('/train', methods=['POST'])
def train():
    try:
        # Run training script as a subprocess so we don't block
        script_path = os.path.join(base_dir, 'train_intent_classifier.py')
        subprocess.Popen(['python', script_path])
        return jsonify({"success": True, "message": "Training started in background. Please wait a few moments for completion."})
    except Exception as e:
        return jsonify({"success": False, "message": str(e)})

@app.route('/api/chat', methods=['POST'])
def chat():
    data = request.json
    user_id = data.get('userId', 0)
    session_id = data.get('sessionId', 'default')
    message = data.get('message', '')
    
    if not message:
        return jsonify({"answer": "Please provide a message.", "success": False})
        
    try:
        # Process through Response Engine Pipeline
        response = engine.process(user_id, session_id, message)
        
        # Format response for the frontend UI compatibility
        response["success"] = True
        if "answer" not in response and "text" in response:
            response["answer"] = response["text"]
            
        return jsonify(response)
    except Exception as e:
        print(f"Error processing chat: {e}")
        return jsonify({"answer": "An internal error occurred in the AI Engine.", "success": False, "error": str(e)})

if __name__ == '__main__':
    # Listen on both 8000 and 8001 mappings as required by the backend proxy script.
    app.run(host='0.0.0.0', port=8001, debug=True)
