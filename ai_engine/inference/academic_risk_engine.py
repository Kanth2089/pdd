"""
StudyTime AI — Academic Risk Engine (Level 8)
Detects high-urgency academic situations and generates
emergency support responses.
"""

import re
from datetime import datetime, timedelta
from typing import Optional, Dict


# ── RISK PATTERNS ─────────────────────────────────────────────────────────────
HIGH_RISK_PATTERNS = [
    r"exam (is |on |was )?tomorrow",
    r"exam (kal|repu) (hai|undhi|undi)",
    r"repu exam undhi",
    r"kal exam hai",
    r"haven'?t studied",
    r"not (prepared|studied|ready)",
    r"haven'?t prepared",
    r"completely behind",
    r"can'?t complete (my )?syllabus",
    r"failing (maths?|physics|chemistry|biology|english|[a-z]+)",
    r"going to fail",
    r"i (will|am going to) fail",
    r"(only|just) (1|2|3|one|two|three) day[s]? (left|remaining)",
    r"last minute",
    r"no time (left|to study)",
    r"haven'?t touched",
    r"didn'?t study",
    r"zero preparation",
    r"starting from scratch",
    r"syllabus (not|incomplete|pending) (completed?|done|finished)",
    r"not completed syllabus",
    r"syllabus complete avvadam ledu",
    r"kuch nahi padha",
    r"(nothing|anything) (studied|prepared|done)",
]

DISTRESS_PATTERNS = [
    r"(i feel|feeling) hopeless",
    r"i (want to|wanna) give up",
    r"(i can'?t|cannot) do (this|it)",
    r"(extremely|very|so) stressed",
    r"mental (health|breakdown)",
    r"panic attack",
    r"can'?t handle (this|it|the pressure)",
    r"(i am|im) losing (my )?mind",
    r"suicid",  # Partial match to catch variants
    r"self[- ]harm",
    r"hurt (myself|yourself)",
]

COMPILED_HIGH_RISK = [re.compile(p, re.IGNORECASE) for p in HIGH_RISK_PATTERNS]
COMPILED_DISTRESS  = [re.compile(p, re.IGNORECASE) for p in DISTRESS_PATTERNS]


class AcademicRiskEngine:
    """
    Detects academic emergencies and generates safe, practical responses.
    Does NOT guarantee exam results or fabricate study data.
    """

    def detect_risk_level(self, text: str, context: dict = None) -> str:
        """
        Returns:
        - 'high'     — Exam is very soon, student is unprepared
        - 'distress' — Student shows signs of severe emotional distress
        - 'none'     — No academic risk detected
        """
        text_lower = text.lower()

        # Check for distress first (higher priority)
        for pattern in COMPILED_DISTRESS:
            if pattern.search(text_lower):
                return "distress"

        # Check for high-risk academic situation
        for pattern in COMPILED_HIGH_RISK:
            if pattern.search(text_lower):
                return "high"

        # Check context for risk (e.g., exam is tomorrow from stored context)
        if context:
            exam_date_str = context.get("exam_date") or context.get("last_exam_date")
            if exam_date_str:
                try:
                    exam_date = datetime.fromisoformat(str(exam_date_str))
                    days_left = (exam_date - datetime.now()).days
                    if days_left <= 1:
                        return "high"
                    if days_left <= 3:
                        return "medium"
                except Exception:
                    pass

        return "none"

    def generate_emergency_plan(
        self,
        subject: Optional[str],
        exam_name: Optional[str],
        hours_available: float,
        context: dict = None
    ) -> Dict:
        """
        Generates a time-boxed emergency study plan.
        Returns a structured response dict.
        """
        subject_str = subject or exam_name or "your exam"
        hours = max(1.0, min(hours_available or 8.0, 24.0))

        # Calculate blocks based on available time
        study_blocks = []
        current_time = datetime.now()
        remaining_hours = hours
        block_duration = 45  # minutes
        break_duration = 10  # minutes

        block_num = 1
        while remaining_hours > 0.5 and block_num <= 12:
            if current_time.hour >= 23:
                # Don't schedule past midnight in emergency
                break

            study_blocks.append({
                "block": block_num,
                "time": current_time.strftime("%I:%M %p"),
                "activity": f"Priority Topic {block_num} — {subject_str}",
                "duration": f"{block_duration} minutes",
                "type": "study"
            })

            current_time += timedelta(minutes=block_duration)

            if block_num % 3 == 0:
                study_blocks.append({
                    "block": f"{block_num}b",
                    "time": current_time.strftime("%I:%M %p"),
                    "activity": "Short Break + Hydrate",
                    "duration": f"{break_duration} minutes",
                    "type": "break"
                })
                current_time += timedelta(minutes=break_duration)
                remaining_hours -= (block_duration + break_duration) / 60
            else:
                remaining_hours -= block_duration / 60

            block_num += 1

        # Build response
        response_text = self._build_emergency_response(subject_str, hours, study_blocks)

        return {
            "type":           "academic_risk",
            "risk_level":     "high",
            "intent":         "academic_risk",
            "response":       response_text,
            "data": {
                "subject":        subject_str,
                "hours_planned":  hours,
                "study_blocks":   study_blocks,
                "total_blocks":   len([b for b in study_blocks if b["type"] == "study"]),
            },
            "action": {
                "type":   "create_timetable",
                "screen": "timetable"
            }
        }

    def _build_emergency_response(self, subject: str, hours: float, blocks: list) -> str:
        study_count = len([b for b in blocks if b.get("type") == "study"])
        return (
            f"⚠️ I understand this is an urgent situation. "
            f"Let's not waste time worrying — let's focus on what we CAN do right now.\n\n"
            f"📌 **Emergency Study Plan for {subject}**\n\n"
            f"Instead of trying to cover everything, focus on:\n"
            f"1️⃣ **High-weightage topics first** — what's most likely to appear in the exam\n"
            f"2️⃣ **Formula sheets / key facts** — quick revision cards\n"
            f"3️⃣ **Previous year questions** — most exam papers repeat patterns\n"
            f"4️⃣ **One topic at a time** — don't jump between subjects\n\n"
            f"I've planned {study_count} focused study blocks of 45 minutes each "
            f"within your available {int(hours)} hours.\n\n"
            f"⚡ Start immediately with the first block. "
            f"Tell me the specific topics you need to cover and I'll prioritize them."
        )

    def generate_distress_response(self) -> Dict:
        """
        Safe, supportive response for students showing signs of distress.
        Does NOT attempt to provide mental health counseling.
        """
        return {
            "type":     "support",
            "risk_level": "distress",
            "intent":   "academic_risk",
            "response": (
                "I can hear that you're going through a very tough time, "
                "and I want you to know that it's okay to feel overwhelmed.\n\n"
                "📌 **Please reach out to someone who can help:**\n"
                "• Talk to a trusted family member or friend\n"
                "• Speak to your school/college counselor\n"
                "• Call a mental health helpline in your area\n\n"
                "Your wellbeing matters far more than any exam. "
                "When you're ready, I'm here to help you with your studies, "
                "but please take care of yourself first. 💙"
            ),
            "action": None
        }

    def get_days_urgency_message(self, days_left: int, exam_name: str) -> str:
        """Returns a contextual urgency message based on days remaining."""
        if days_left < 0:
            return f"Your {exam_name} exam has already passed."
        if days_left == 0:
            return f"⚠️ Your {exam_name} exam is TODAY! Focus on quick revision only."
        if days_left == 1:
            return f"⚠️ Your {exam_name} exam is TOMORROW. Use the time left wisely."
        if days_left <= 3:
            return f"⏰ Only {days_left} days left for your {exam_name} exam. High priority mode!"
        if days_left <= 7:
            return f"📅 {days_left} days remaining for {exam_name}. Intensify your preparation now."
        if days_left <= 14:
            return f"📅 {days_left} days for {exam_name}. Good time to start focused revision."
        return f"📅 {days_left} days remaining for {exam_name}. You have time — stay consistent."
