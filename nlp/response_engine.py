import os
import joblib
from preprocessing import NLPPreprocessor
from context_manager import ContextManager
from study_engine import StudyEngine
from question_generator import QuestionGenerator
from timetable_engine import TimetableEngine
from exam_engine import ExamEngine

class ResponseEngine:
    def __init__(self, model_dir):
        self.model_dir = model_dir
        self.preprocessor = NLPPreprocessor()
        self.context_manager = ContextManager()
        self.study_engine = StudyEngine()
        self.question_generator = QuestionGenerator()
        self.timetable_engine = TimetableEngine()
        self.exam_engine = ExamEngine()
        
        self._load_models()
        
    def _load_models(self):
        try:
            self.model = joblib.load(os.path.join(self.model_dir, 'intent_model.pkl'))
            self.vectorizer = joblib.load(os.path.join(self.model_dir, 'tfidf_vectorizer.pkl'))
            self.label_encoder = joblib.load(os.path.join(self.model_dir, 'label_encoder.pkl'))
            self.model_loaded = True
        except Exception as e:
            print(f"Failed to load models: {e}")
            self.model_loaded = False
            
    def _predict_intent(self, text):
        import re
        # Explicit regex override for question requests
        if re.search(r'(give|generate|ask|show|provide).*\d*\s*question', text.lower()) or re.search(r'\d+\s*question', text.lower()):
            return "generate_questions", 1.0
            
        if not self.model_loaded:
            return "unknown", 0.0
            
        clean_text = self.preprocessor.clean_text(text)
        vec = self.vectorizer.transform([clean_text])
        
        # Determine confidence
        if hasattr(self.model, "predict_proba"):
            probs = self.model.predict_proba(vec)[0]
            max_prob = max(probs)
            pred_idx = probs.argmax()
        else:
            # LinearSVC doesn't have predict_proba natively without calibration
            decision = self.model.decision_function(vec)[0]
            # Fake confidence for SVM margins
            max_prob = min(max(abs(decision.max()) / 2.0, 0.4), 0.99)
            pred_idx = decision.argmax()

        intent = self.label_encoder.inverse_transform([pred_idx])[0]
        return intent, max_prob

    def process(self, user_id, session_id, message):
        intent, confidence = self._predict_intent(message)
        
        # Low confidence handling
        if confidence < 0.3:
            return {
                "answer": "I'm not completely sure I understood that. Could you clarify if you want practice questions, study plan advice, or to view your timetable?",
                "intent": "unknown",
                "confidence": confidence
            }
            
        # Update Context Memory
        context = self.context_manager.process_message(session_id, message, intent)
        
        # Handle specific intents
        if intent in ["generate_questions", "generate_mcqs", "generate_more_questions"]:
            res = self.question_generator.generate_questions(user_id, session_id, context)
            res["intent"] = intent
            res["confidence"] = confidence
            if "answer" not in res and "text" in res:
                res["answer"] = res["text"]
            return res
            
        elif intent in ["study_plan", "revision_plan"]:
            ans = self.study_engine.generate_study_recommendation(user_id, context)
            return {"answer": ans, "intent": intent, "confidence": confidence}
            
        elif intent in ["study_timetable", "create_timetable"]:
            res = self.timetable_engine.process_intent(intent, context)
            res["intent"] = intent
            res["confidence"] = confidence
            res["answer"] = res["text"]
            return res
            
        elif intent in ["app_navigation", "books", "mock_test", "profile"]:
            res = self.exam_engine.process_intent(intent, context)
            res["intent"] = intent
            res["confidence"] = confidence
            res["answer"] = res["text"]
            return res
            
        elif intent == "greeting":
            return {"answer": "Hello! I am your AI Study Assistant. I can generate practice questions, create study plans, and help you navigate the app. How can I help you today?", "intent": intent}
        elif intent == "goodbye":
            return {"answer": "Goodbye! Happy studying!", "intent": intent}
        elif intent == "thanks":
            return {"answer": "You're welcome! Let me know if you need more questions.", "intent": intent}
            
        # Handle Subject/Exam Intents
        SUBJECT_INTENTS = ["POLICE_EXAM", "UPSC_EXAM", "BANKING_EXAM", "RAILWAY_EXAM", "SSC_EXAM", "GROUPS_EXAM",
                           "GENERAL_KNOWLEDGE", "POLITY", "HISTORY", "GEOGRAPHY", "ECONOMY", "SCIENCE", 
                           "REASONING", "QUANTITATIVE_APTITUDE", "ENGLISH", "CURRENT_AFFAIRS", "FACTUAL_QUESTION"]
                           
        if intent in SUBJECT_INTENTS:
            subject_name = intent.replace("_", " ").title()
            return {
                "answer": f"I see you are asking about {subject_name}. As an offline Study Assistant, I don't write articles, but I can test your knowledge! Try asking: 'Give me 10 {subject_name} questions' to start practicing.",
                "intent": intent,
                "confidence": confidence
            }
            
        # Fallback for irrelevant queries
        return {
            "answer": "I'm a 100% offline Study Assistant. I can't write essays or explain concepts directly, but I CAN test your knowledge! Try asking me: 'Give me 10 questions for Modern History' or any other subject.",
            "intent": intent,
            "confidence": confidence
        }
