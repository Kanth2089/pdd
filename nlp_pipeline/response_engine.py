import json
from .model_loader import load_models

class NLPResponseEngine:
    def __init__(self):
        self.classifier, self.vectorizer, self.label_encoder = load_models()
        self.context_memory = {}

    def get_intent(self, text):
        X = self.vectorizer.transform([text])
        probs = self.classifier.predict_proba(X)[0]
        max_prob = max(probs)
        if max_prob < 0.4:
            return "unknown", max_prob
        intent_idx = probs.argmax()
        return self.label_encoder.classes_[intent_idx], max_prob

    def process_message(self, user_id, session_id, message, profile=None):
        intent, confidence = self.get_intent(message)
        
        # Level 3: Context Memory
        if session_id not in self.context_memory:
            self.context_memory[session_id] = []
        self.context_memory[session_id].append({"msg": message, "intent": intent})
        
        # Build Response
        response = self.route_intent(intent, message, profile)
        return {
            "intent": intent,
            "confidence": confidence,
            "response": response
        }

    def route_intent(self, intent, message, profile):
        if intent == "study_plan":
            return self.generate_study_plan(profile)
        elif intent == "motivation":
            return "You can do this! Remember why you started and keep pushing forward."
        elif intent == "progress":
            return "You have completed 60% of your weekly targets. Keep it up!"
        elif intent == "mcq":
            return "Here are some practice questions for you..."
        elif intent == "greeting":
            name = profile.get("name", "Student") if profile else "Student"
            return f"Hello {name}! I am your Elite Study Coach. How can I help you today?"
        else:
            return "I am an elite study coach, but I am still learning that topic."

    def generate_study_plan(self, profile):
        level = profile.get("study_level", "intermediate") if profile else "beginner"
        if level == "beginner":
            return "Beginner Plan: 3-4 study sessions, fundamental topics, regular revision."
        elif level == "intermediate":
            return "Intermediate Plan: Subject rotation, mock tests, revision schedule."
        else:
            return "Advanced Plan: Intensive exam prep, advanced revision, mock tests, weak topic improvement."

engine = NLPResponseEngine()
