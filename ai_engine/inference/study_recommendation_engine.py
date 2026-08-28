"""
StudyTime AI — Study Recommendation Engine (Level 5, 6, 7)
Generates personalized study recommendations based on:
- User level (Beginner / Intermediate / Advanced)
- Exam proximity
- Weak/strong subjects
- Study history
- Available hours
- Goals
"""

import random
from datetime import datetime, timedelta
from typing import Optional, List, Dict


# ── STUDY TECHNIQUES KNOWLEDGE BASE ──────────────────────────────────────────
TECHNIQUES = {
    "active_recall": {
        "name": "Active Recall",
        "description": "Test yourself on the material instead of re-reading.",
        "best_for": ["revision", "memorization", "exam_prep"],
        "duration": "25-45 minutes",
    },
    "spaced_repetition": {
        "name": "Spaced Repetition",
        "description": "Review material at increasing intervals to strengthen long-term memory.",
        "best_for": ["vocabulary", "formulas", "dates", "concepts"],
        "duration": "15-30 minutes daily",
    },
    "pomodoro": {
        "name": "Pomodoro Technique",
        "description": "25 minutes focused study + 5 minute break. After 4 cycles, take a 30-minute break.",
        "best_for": ["concentration", "avoiding procrastination", "large topics"],
        "duration": "25+5 minutes cycles",
    },
    "mind_mapping": {
        "name": "Mind Mapping",
        "description": "Create visual diagrams connecting concepts to improve understanding.",
        "best_for": ["complex topics", "relationships between concepts", "overview"],
        "duration": "20-40 minutes",
    },
    "practice_problems": {
        "name": "Practice Problems",
        "description": "Solve previous year questions and mock tests.",
        "best_for": ["mathematics", "physics", "aptitude", "reasoning"],
        "duration": "45-90 minutes",
    },
    "feynman": {
        "name": "Feynman Technique",
        "description": "Explain the concept in simple language as if teaching someone else.",
        "best_for": ["difficult concepts", "understanding", "science subjects"],
        "duration": "20-30 minutes",
    },
    "cornell_notes": {
        "name": "Cornell Notes",
        "description": "Structured note-taking with key points, notes, and summaries.",
        "best_for": ["lectures", "textbook reading", "new topics"],
        "duration": "30-60 minutes",
    },
}

EXAM_SUBJECT_PRIORITIES = {
    "police_si":  ["general knowledge", "aptitude", "reasoning", "english", "current affairs"],
    "banking":    ["aptitude", "reasoning", "english", "general knowledge", "computer science"],
    "railway":    ["general knowledge", "mathematics", "reasoning", "general science"],
    "upsc":       ["polity", "history", "geography", "economics", "general science", "current affairs"],
    "ssc":        ["mathematics", "reasoning", "english", "general knowledge"],
    "appsc":      ["general knowledge", "aptitude", "reasoning", "english", "history", "geography"],
    "tspsc":      ["general knowledge", "aptitude", "reasoning", "english", "history", "geography"],
    "jee":        ["mathematics", "physics", "chemistry"],
    "neet":       ["biology", "chemistry", "physics"],
    "groups":     ["general knowledge", "history", "polity", "aptitude", "reasoning"],
    "school":     ["mathematics", "science", "english", "social studies"],
    "college":    ["core subjects", "programming", "mathematics"],
    "default":    ["mathematics", "general knowledge", "english", "reasoning"],
}

DAILY_HOURS_TO_SESSIONS = {
    (0, 2):    {"beginner": 2,  "intermediate": 2,  "advanced": 2},
    (2, 4):    {"beginner": 3,  "intermediate": 4,  "advanced": 4},
    (4, 6):    {"beginner": 4,  "intermediate": 5,  "advanced": 6},
    (6, 8):    {"beginner": 5,  "intermediate": 6,  "advanced": 8},
    (8, 999):  {"beginner": 6,  "intermediate": 8,  "advanced": 10},
}


class StudyRecommendationEngine:
    """
    Generates personalized study plans and technique recommendations.
    All data comes from the user's actual profile — never fabricated.
    """

    def get_user_level(self, profile: dict) -> str:
        """Determine study level based on profile data."""
        exam_attempts = profile.get("exam_attempts", [])
        study_streak  = profile.get("study_streak", 0)
        avg_score     = profile.get("avg_accuracy", 0)

        if not exam_attempts or study_streak < 3:
            return "beginner"
        if avg_score >= 75 and study_streak >= 10:
            return "advanced"
        return "intermediate"

    def get_daily_recommendation(self, profile: dict, context: dict, history: list = None) -> Dict:
        """
        Generate today's study recommendation based on profile + context.
        """
        username      = profile.get("username", "Student")
        weak_subjects = profile.get("weak_subjects", [])
        exam_name     = context.get("active_exam") or profile.get("target_exam", "")
        exam_date_str = context.get("exam_date") or profile.get("exam_date")
        daily_hours   = float(profile.get("daily_available_hours", 4))
        level         = self.get_user_level(profile)

        # Calculate days to exam
        days_to_exam  = None
        if exam_date_str:
            try:
                exam_dt   = datetime.fromisoformat(str(exam_date_str))
                days_to_exam = (exam_dt - datetime.now()).days
            except Exception:
                pass

        # Last studied subjects from history
        last_studied = []
        if history:
            last_studied = [h.get("subject") for h in history[-3:] if h.get("subject")]

        # Priority subjects for today
        priority_subjects = self._get_priority_subjects(
            exam_name, weak_subjects, last_studied, level, days_to_exam
        )

        # Generate sessions
        sessions = self._generate_sessions(priority_subjects, daily_hours, level, days_to_exam)

        # Build recommendation message
        message = self._build_recommendation_message(
            username, priority_subjects, weak_subjects, exam_name,
            days_to_exam, level, sessions
        )

        return {
            "type":     "recommendation",
            "intent":   "what_to_study",
            "response": message,
            "data": {
                "level":             level,
                "sessions":          sessions,
                "priority_subjects": priority_subjects,
                "days_to_exam":      days_to_exam,
                "daily_hours":       daily_hours,
            },
            "action": {
                "type":   "create_timetable",
                "screen": "timetable"
            }
        }

    def _get_priority_subjects(
        self,
        exam_name: str,
        weak_subjects: list,
        last_studied: list,
        level: str,
        days_to_exam: Optional[int]
    ) -> list:
        """Returns an ordered list of priority subjects for today."""

        # Base subjects from exam type
        exam_key = "default"
        if exam_name:
            for key in EXAM_SUBJECT_PRIORITIES:
                if key in exam_name.lower():
                    exam_key = key
                    break

        base_subjects = list(EXAM_SUBJECT_PRIORITIES[exam_key])

        # Boost weak subjects to front
        priority = []
        for sub in weak_subjects:
            sub_lower = sub.lower()
            if sub_lower not in [s.lower() for s in priority]:
                priority.insert(0, sub)

        # Add base subjects not already in priority
        for sub in base_subjects:
            if sub.lower() not in [p.lower() for p in priority]:
                priority.append(sub)

        # Avoid repeating what was just studied (balance rotation)
        if last_studied and len(priority) > len(last_studied):
            for s in last_studied:
                if priority and priority[0].lower() == s.lower():
                    priority = priority[1:] + [priority[0]]

        # Limit based on level
        limits = {"beginner": 2, "intermediate": 3, "advanced": 4}
        return priority[:limits.get(level, 3)]

    def _generate_sessions(
        self, subjects: list, daily_hours: float, level: str, days_to_exam: Optional[int]
    ) -> list:
        """Generate time-block sessions for the day."""
        sessions = []
        now = datetime.now()

        # Start from next available hour (don't schedule in past)
        start_hour = now.hour + 1
        if start_hour >= 22:
            start_hour = 8  # too late today, will be for tomorrow

        current = now.replace(hour=start_hour, minute=0, second=0, microsecond=0)

        # Session params per level
        params = {
            "beginner":     {"study": 30, "break": 15, "sessions_per_sub": 1},
            "intermediate": {"study": 45, "break": 15, "sessions_per_sub": 2},
            "advanced":     {"study": 60, "break": 10, "sessions_per_sub": 2},
        }
        p = params.get(level, params["intermediate"])

        # If near exam, intensify
        if days_to_exam is not None and days_to_exam <= 7:
            p["study"] = max(p["study"], 50)
            p["break"] = min(p["break"], 10)

        total_minutes = daily_hours * 60
        used_minutes  = 0
        session_count = 0

        for subject in subjects:
            for _ in range(p["sessions_per_sub"]):
                if used_minutes >= total_minutes or current.hour >= 22:
                    break

                sessions.append({
                    "time":     current.strftime("%I:%M %p"),
                    "subject":  subject.title(),
                    "activity": self._get_activity(subject, level, days_to_exam),
                    "duration": f"{p['study']} min",
                    "type":     "study",
                })
                current += timedelta(minutes=p["study"])
                used_minutes += p["study"]
                session_count += 1

                # Add break
                if used_minutes < total_minutes and current.hour < 22:
                    sessions.append({
                        "time":     current.strftime("%I:%M %p"),
                        "subject":  "Break",
                        "activity": random.choice(["Rest & Hydrate", "Short Walk", "Deep Breathing"]),
                        "duration": f"{p['break']} min",
                        "type":     "break",
                    })
                    current += timedelta(minutes=p["break"])
                    used_minutes += p["break"]

        return sessions

    def _get_activity(self, subject: str, level: str, days_to_exam: Optional[int]) -> str:
        """Return appropriate activity for subject + level + urgency."""
        sub_lower = subject.lower()

        if days_to_exam is not None and days_to_exam <= 3:
            return "Quick Revision + Key Points"

        if level == "beginner":
            return "Concept Learning + Notes"
        if level == "advanced":
            if any(kw in sub_lower for kw in ["mathematics", "physics", "aptitude", "reasoning"]):
                return "Practice Problems + Mock Questions"
            return "Advanced Revision + Previous Papers"

        # Intermediate
        if any(kw in sub_lower for kw in ["mathematics", "physics", "aptitude"]):
            return "Concept Review + Practice Problems"
        return "Topic Study + Active Recall"

    def _build_recommendation_message(
        self, username, priority, weak_subjects, exam_name,
        days_to_exam, level, sessions
    ) -> str:
        study_sessions = [s for s in sessions if s.get("type") == "study"]
        parts = [f"Hi {username}! Here's your personalized study plan:\n"]

        if days_to_exam is not None:
            if days_to_exam <= 1:
                parts.append(f"⚠️ Your exam is very soon! Focus mode activated.")
            elif days_to_exam <= 7:
                parts.append(f"📅 {days_to_exam} days left for {exam_name} — let's intensify!")
            else:
                parts.append(f"📅 {days_to_exam} days to {exam_name}. Stay consistent!")

        if weak_subjects:
            parts.append(f"\n🎯 Priority subjects (weak areas first): **{', '.join(weak_subjects[:3])}**")

        if priority:
            parts.append(f"\n📚 Today's focus: {', '.join(p.title() for p in priority)}")

        parts.append(f"\n⏱️ Scheduled {len(study_sessions)} study sessions today.")
        parts.append(
            f"\n💡 Technique tip: Use **{random.choice(list(TECHNIQUES.values()))['name']}** "
            f"for best results at your {level} level."
        )

        return "\n".join(parts)

    def get_technique_recommendation(self, context: str, level: str) -> str:
        """Recommend study techniques based on context."""
        context_lower = context.lower()

        if any(w in context_lower for w in ["revision", "revise", "review"]):
            technique = TECHNIQUES["active_recall"]
        elif any(w in context_lower for w in ["formula", "vocabulary", "memorize", "remember"]):
            technique = TECHNIQUES["spaced_repetition"]
        elif any(w in context_lower for w in ["focus", "concentrate", "procrastinat", "distract"]):
            technique = TECHNIQUES["pomodoro"]
        elif any(w in context_lower for w in ["mathematics", "maths", "physics", "aptitude", "problem"]):
            technique = TECHNIQUES["practice_problems"]
        elif any(w in context_lower for w in ["understand", "concept", "explain", "difficult"]):
            technique = TECHNIQUES["feynman"]
        else:
            technique = random.choice(list(TECHNIQUES.values()))

        return (
            f"💡 **Recommended Technique: {technique['name']}**\n"
            f"{technique['description']}\n"
            f"Ideal duration: {technique['duration']}\n"
            f"Best for: {', '.join(technique['best_for'])}"
        )

    def get_what_to_do_after_study(self, last_subject: str, study_duration: float) -> str:
        """Recommend what to do after a study session."""
        if study_duration >= 2:
            return (
                f"Great job studying {last_subject} for {study_duration:.0f} hours! 🎉\n"
                f"I recommend:\n"
                f"1️⃣ Take a 15-minute break — walk, stretch, hydrate\n"
                f"2️⃣ Do a quick 5-minute Active Recall test on what you just studied\n"
                f"3️⃣ Then switch to a different subject for better retention\n"
                f"4️⃣ End the session with a MCQ practice set"
            )
        return (
            f"Good session on {last_subject}! 👍\n"
            f"Take a short 5-10 minute break, then either:\n"
            f"• Continue with the next topic in {last_subject}, OR\n"
            f"• Switch to practice questions to reinforce what you learned"
        )
