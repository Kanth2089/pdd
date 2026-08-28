"""
StudyTime AI — MCQ Engine (Level 6)
Retrieves practice questions from the pdd database.
Supports subject, exam category, difficulty, and count filtering.
Never calls external APIs.
"""

import json
import random
import logging
from typing import Optional, List, Dict

logger = logging.getLogger(__name__)


class McqEngine:
    def __init__(self, db_conn=None):
        self.db = db_conn

    def generate_study_notes(self, subject: str) -> dict:
        """Generate study notes/points from database explanations."""
        if not subject:
            return {"type": "text", "response": "Could you please specify which subject you want notes for?"}

        try:
            cursor = self.db.cursor(dictionary=True)
            query = "SELECT DISTINCT explanation FROM exam_questions WHERE LOWER(subject) LIKE %s AND explanation IS NOT NULL AND explanation != '' ORDER BY RAND() LIMIT 5"
            cursor.execute(query, (f"%{subject.lower()}%",))
            rows = cursor.fetchall()
            cursor.close()
            
            if not rows:
                return {"type": "text", "response": f"I don't have enough facts about {subject.title()} in my knowledge base yet."}
                
            points = [f"• {row['explanation']}" for row in rows]
            response_text = f"Here are some key points about **{subject.title()}**:\n\n" + "\n".join(points)
            
            return {
                "type": "text",
                "intent": "study_notes",
                "response": response_text,
                "success": True
            }
        except Exception as e:
            logger.error(f"Failed to generate study notes: {e}")
            return {"type": "text", "response": "I'm having trouble retrieving study notes right now."}

    def generate(
        self,
        user_id: int,
        subject: Optional[str],
        count: int = 10,
        difficulty: Optional[str] = None,
        exam_category: Optional[str] = None,
        topic: Optional[str] = None,
    ) -> Dict:
        """
        Retrieve questions from DB, filtered by parameters.
        Falls back to template-based questions if DB has insufficient data.
        """
        count = max(1, min(count, 500))  # Cap at 500 per request
        questions = []

        # 1. Try DB first
        if self.db:
            questions = self._fetch_from_db(subject, count, difficulty, exam_category, topic)

        # 2. If DB questions are insufficient, generate local MCQs
        if len(questions) < count:
            local_qs = self._generate_local_mcqs(subject or exam_category, count - len(questions), difficulty)
            questions.extend(local_qs)

        random.shuffle(questions)
        selected = questions[:count]

        if not selected:
            return {
                "type":     "text",
                "intent":   "mcq_generation",
                "response": (
                    f"I couldn't find any questions for "
                    f"{subject or exam_category or 'the requested category'}. "
                    "Please try a different subject or check back later."
                ),
            }

        found_count = len(selected)
        subj_str = subject or exam_category or "General"
        diff_str = f" ({difficulty})" if difficulty else ""

        msg = f"Here are **{found_count} practice questions** for **{subj_str}**{diff_str}! Good luck! 🎯"

        return {
            "type":     "questions",
            "intent":   "mcq_generation",
            "response": msg,
            "data": {
                "subject":  subj_str,
                "count":    found_count,
                "questions": selected
            },
            "action": {
                "type":   "show_questions",
                "screen": "exams",
                "params": {
                    "subject":    subj_str,
                    "difficulty": difficulty or "Medium",
                    "count":      found_count,
                }
            }
        }

    def _fetch_from_db(
        self,
        subject: Optional[str],
        count: int,
        difficulty: Optional[str],
        exam_category: Optional[str],
        topic: Optional[str],
    ) -> List[dict]:
        """Fetch from question_bank and generated_question_bank tables."""
        questions = []
        try:
            cursor = self.db.cursor(dictionary=True)

            # Build WHERE clauses
            conditions = []
            params     = []

            if subject:
                conditions.append("(LOWER(subject) LIKE %s OR LOWER(topic) LIKE %s)")
                params.extend([f"%{subject.lower()}%", f"%{subject.lower()}%"])

            if exam_category:
                conditions.append("LOWER(category) LIKE %s")
                params.append(f"%{exam_category.lower()}%")

            if topic:
                conditions.append("LOWER(topic) LIKE %s")
                params.append(f"%{topic.lower()}%")

            if difficulty:
                conditions.append("LOWER(difficulty) = %s")
                params.append(difficulty.lower())

            where_clause = "WHERE " + " AND ".join(conditions) if conditions else ""

            # Try question_bank
            for table in ("question_bank", "generated_question_bank", "exam_questions"):
                try:
                    q = f"""
                        SELECT question, option_a, option_b, option_c, option_d,
                               correct_answer, explanation, difficulty, subject, topic
                        FROM {table}
                        {where_clause}
                        ORDER BY RAND()
                        LIMIT %s
                    """
                    cursor.execute(q, params + [count - len(questions)])
                    rows = cursor.fetchall()
                    for row in rows:
                        questions.append(self._format_question(row))
                    if len(questions) >= count:
                        break
                except Exception:
                    continue  # Table might not exist

            cursor.close()
        except Exception as e:
            logger.error(f"McqEngine DB error: {e}")

        return questions

    def _format_question(self, row: dict) -> dict:
        """Standardize question format."""
        opt_a = row.get("option_a", "")
        opt_b = row.get("option_b", "")
        opt_c = row.get("option_c", "")
        opt_d = row.get("option_d", "")
        
        # Ensure answer is a label (A, B, C, or D)
        raw_ans = row.get("correct_answer", "A").strip()
        ans_label = "A"
        if raw_ans.upper() in ["A", "B", "C", "D"]:
            ans_label = raw_ans.upper()
        else:
            # Try to match the text
            if raw_ans == opt_a: ans_label = "A"
            elif raw_ans == opt_b: ans_label = "B"
            elif raw_ans == opt_c: ans_label = "C"
            elif raw_ans == opt_d: ans_label = "D"
            
        return {
            "question":    row.get("question", ""),
            "options":     [opt_a, opt_b, opt_c, opt_d],
            "answer":      ans_label,
            "explanation": row.get("explanation", ""),
            "difficulty":  row.get("difficulty", "Medium"),
            "subject":     row.get("subject", "General"),
            "topic":       row.get("topic", "General"),
        }

    def _generate_local_mcqs(self, subject: str, count: int, difficulty: Optional[str]) -> List[dict]:
        """Load questions from local offline knowledge base."""
        import os
        import json
        
        base_dir = os.path.join(os.path.dirname(__file__), "knowledge")
        safe_subject = subject.lower().replace(" ", "_").replace("ystems", "ystems").replace("management", "management")
        file_path = os.path.join(base_dir, f"{safe_subject}.json")
        
        result = []
        if os.path.exists(file_path):
            try:
                with open(file_path, "r", encoding="utf-8") as f:
                    data = json.load(f)
                    
                random.shuffle(data)
                result = data[:count]
            except Exception as e:
                logger.error(f"Error loading local knowledge base for {subject}: {e}")
                
        # If no local file, try generic fallback
        if not result:
            logger.info(f"No local knowledge base found for {subject}")
            
        return result

    def get_question_count(self, subject: str, exam_category: str = None) -> int:
        """Get total available questions for a subject/category."""
        if not self.db:
            return 0
        total = 0
        try:
            cursor = self.db.cursor()
            for table in ("question_bank", "generated_question_bank"):
                try:
                    cursor.execute(
                        f"SELECT COUNT(*) FROM {table} WHERE LOWER(subject) LIKE %s",
                        (f"%{subject.lower()}%",)
                    )
                    row = cursor.fetchone()
                    if row:
                        total += row[0]
                except Exception:
                    pass
            cursor.close()
        except Exception as e:
            logger.error(f"Question count error: {e}")
        return total
