import sys
import os
import logging
import json
from typing import Dict

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

from inference.model_loader import get_model_loader
from inference.entity_extractor import EntityExtractor
from inference.mcq_engine import McqEngine
from inference.timetable_engine import TimetableEngine
from inference.context_manager import ContextManager
from inference.progress_engine import ProgressEngine

logger = logging.getLogger(__name__)

class ResponseEngine:
    def __init__(self, db_conn=None):
        self.db = db_conn
        self.model_loader = get_model_loader()
        self.entity_extractor = EntityExtractor()
        self.mcq_engine = McqEngine(db_conn)
        self.timetable_engine = TimetableEngine(db_conn)
        self.context_mgr = ContextManager()
        self.progress_engine = ProgressEngine(db_conn)
        
        # Load app knowledge base
        kb_path = os.path.join(BASE_DIR, "dataset", "app_knowledge.json")
        try:
            with open(kb_path, 'r', encoding='utf-8') as f:
                self.knowledge_base = json.load(f)
            logger.info("Loaded app_knowledge.json")
        except Exception as e:
            logger.error(f"Failed to load knowledge base: {e}")
            self.knowledge_base = {}

        # Load factual knowledge base
        self.factual_kb = []
        kb_dir = os.path.join(BASE_DIR, "dataset", "knowledge_base")
        if os.path.exists(kb_dir):
            for file in os.listdir(kb_dir):
                if file.endswith('.json'):
                    try:
                        with open(os.path.join(kb_dir, file), 'r', encoding='utf-8') as f:
                            self.factual_kb.extend(json.load(f))
                        logger.info(f"Loaded factual kb: {file}")
                    except Exception as e:
                        logger.error(f"Failed to load {file}: {e}")

        logger.info(f"ResponseEngine ready. Model loaded: {self.model_loader.is_loaded}")

    def process_message(self, user_id: int, session_id: str, message: str) -> Dict:
        if not message or not message.strip():
            return {"type": "error", "intent": "error", "response": "Please send a message."}

        clean_msg = message.lower().strip()

        # ── 1. App-Scope Classification ──────────────────────────────
        scope_label, scope_confidence = self.model_loader.predict_app_scope(clean_msg)
        
        # ── Strict App-Scope Check ────────────────────────────
        CONFIDENCE_THRESHOLD = 0.65
        if scope_label == "out_of_scope" or scope_confidence < CONFIDENCE_THRESHOLD:
            return {
                "type": "text",
                "intent": "out_of_scope",
                "confidence": scope_confidence,
                "response": "Sorry, I can only answer questions related to this application, competitive exams, competitive-exam books, and their preparation topics."
            }

        # ── 2. Intent Classification ────────────────────────────────────
        intent, confidence = self.model_loader.predict(clean_msg)
        
        # ── Extract Entities ─────────────────────────────────────────
        entities = self.entity_extractor.extract_entities(clean_msg)
        subject = entities.get("SUBJECT")
        exam = entities.get("EXAM")
        
        # ── Strict Intent Confidence Check ────────────────────────
        if confidence < CONFIDENCE_THRESHOLD or intent == "unknown":
            return {
                "type": "text",
                "intent": "unknown",
                "confidence": confidence,
                "response": "Sorry, I can only answer questions related to this application, competitive exams, competitive-exam books, and their preparation topics."
            }
            
        # ── Greeting handler ─────────────────────────────────────────
        if intent == "greeting":
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": self.knowledge_base.get("greeting",
                    "Hello! I'm your AI Study Tutor. Ask me about timetables, books, exams, or practice questions!")
            }

        # ── Dynamic Features (Sub-engines) ───────────────────────────
        elif intent in ["generate_questions", "POLICE_EXAM", "UPSC_EXAM", "BANKING_EXAM", "RAILWAY_EXAM", "SSC_EXAM", "GROUPS_EXAM", "GENERAL_KNOWLEDGE", "POLITY", "HISTORY", "GEOGRAPHY", "ECONOMY", "SCIENCE", "REASONING", "QUANTITATIVE_APTITUDE", "ENGLISH", "CURRENT_AFFAIRS"]:
            count = entities.get("NUMBER", 5)
            if not isinstance(count, int):
                count = 5
            
            # Use intent as fallback subject/category
            inferred_subject = intent.replace("_EXAM", "").replace("_", " ").title()
            if intent == "generate_questions":
                inferred_subject = subject or exam
                
            difficulty = entities.get("DIFFICULTY")
            result = self.mcq_engine.generate(
                user_id=user_id,
                subject=subject or inferred_subject,
                count=count,
                difficulty=difficulty,
                exam_category=exam or inferred_subject
            )
            return result

        elif intent == "create_timetable":
            return self.timetable_engine.generate(
                user_id=user_id,
                subject=subject,
                time_context=clean_msg,
                exam_name=exam
            )

        elif intent == "study_notes":
            return self.mcq_engine.generate_study_notes(subject)

        elif intent in ("view_timetable", "TIMETABLE_VIEW"):
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": "Your timetable is on the Timetable tab in the dashboard. Tap it to see your schedule.",
                "action": {"type": "navigate", "screen": "timetable"}
            }
            
        # ── Dynamic Counts from DB ──────────────────────────────────
        elif intent == "BOOK_COUNT":
            count = 0
            if self.db:
                try:
                    cursor = self.db.cursor()
                    cursor.execute("SELECT COUNT(*) FROM books")
                    count = cursor.fetchone()[0]
                    cursor.close()
                except Exception as e:
                    logger.error(f"DB Error on BOOK_COUNT: {e}")
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": f"There are currently {count} books available in the application."
            }
            
        elif intent == "USER_COUNT":
            count = 0
            if self.db:
                try:
                    cursor = self.db.cursor()
                    cursor.execute("SELECT COUNT(*) FROM users")
                    count = cursor.fetchone()[0]
                    cursor.close()
                except Exception as e:
                    logger.error(f"DB Error on USER_COUNT: {e}")
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": f"There are currently {count} users registered in the application."
            }
            
        elif intent == "QUESTION_COUNT":
            count = 0
            if self.db:
                try:
                    cursor = self.db.cursor()
                    cursor.execute("SELECT COUNT(*) FROM questions")
                    count = cursor.fetchone()[0]
                    cursor.close()
                except Exception as e:
                    logger.error(f"DB Error on QUESTION_COUNT: {e}")
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": f"There are currently {count} questions available."
            }
            
        elif intent == "BOOK_SEARCH":
            resp = "Please check the Books tab for available books."
            if self.db:
                try:
                    cursor = self.db.cursor()
                    search_cat = ""
                    for cat in ["police", "upsc", "banking", "railway", "ssc", "groups"]:
                        if cat in clean_msg:
                            search_cat = cat
                            break
                    if search_cat:
                        cursor.execute("SELECT book_name, category FROM books WHERE LOWER(category) LIKE %s LIMIT 5", (f"%{search_cat}%",))
                    else:
                        cursor.execute("SELECT book_name, category FROM books LIMIT 5")
                    rows = cursor.fetchall()
                    cursor.close()
                    if rows:
                        resp = "Here are some books I found from the database:\n"
                        for r in rows:
                            resp += f"• **{r[0]}** ({r[1]})\n"
                        resp += "\nYou can find these and more in the Syllabus Books section!"
                    else:
                        resp = "I couldn't find specific books for that category right now. Please check the Books tab."
                except Exception as e:
                    logger.error(f"DB Error on BOOK_SEARCH: {e}")
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": resp
            }
            
        elif intent == "OUT_OF_SCOPE":
            return {
                "type": "text",
                "intent": "out_of_scope",
                "confidence": confidence,
                "response": "Sorry, I can only answer questions related to this application, competitive exams, competitive-exam books, and their preparation topics."
            }

        elif intent == "FACTUAL_QUESTION":
            # Very simple mock search across keywords
            for fact in self.factual_kb:
                if any(kw.lower() in clean_msg for kw in fact.get('keywords', [])):
                    return {
                        "type": "text",
                        "intent": intent,
                        "confidence": confidence,
                        "response": fact['answer']
                    }
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": "I don't have that information in my current knowledge base."
            }

        # ── Route to Knowledge Base ─────────────────────────────────
        if intent in self.knowledge_base:
            return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": self.knowledge_base[intent]
            }
        else:
             return {
                "type": "text",
                "intent": intent,
                "confidence": confidence,
                "response": "Sorry, I can only answer questions related to this application, competitive exams, competitive-exam books, and their preparation topics."
            }

