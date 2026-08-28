"""
StudyTime AI — Context Manager (Level 3)
Maintains rich conversation context with TTL-based cleanup.
Tracks: exam, subjects, study history, goals, intents chain.
"""

import time
import json
from typing import Dict, Optional, List
from datetime import datetime, timedelta


class ContextManager:
    """
    In-memory context store for conversation sessions.
    Context TTL: 30 minutes by default.
    
    Per-session context stores:
    - Last intent
    - Active exam + exam_date
    - Weak subjects
    - Strong subjects
    - Active subject
    - Last studied subject + duration
    - Current goal
    - Intent chain (last 5)
    - Previous entities
    - User preferences (language, etc.)
    - Conversation turn count
    """

    def __init__(self, ttl_seconds: int = 1800):  # 30 minutes TTL
        self.sessions: Dict[str, dict] = {}
        self.TTL = ttl_seconds

    # ── LIFECYCLE ─────────────────────────────────────────────────────────────

    def _clean_expired(self):
        """Remove sessions that have been inactive beyond TTL."""
        now = time.time()
        expired = [
            sid for sid, data in self.sessions.items()
            if now - data.get("_last_active", 0) > self.TTL
        ]
        for sid in expired:
            del self.sessions[sid]

    def _get_or_create(self, session_id: str) -> dict:
        self._clean_expired()
        if session_id not in self.sessions:
            self.sessions[session_id] = {
                "_last_active":     time.time(),
                "_turn":            0,
                "last_intent":      None,
                "intent_chain":     [],   # Last 5 intents
                "active_exam":      None,
                "exam_date":        None,
                "active_subject":   None,
                "weak_subjects":    [],
                "strong_subjects":  [],
                "last_subject":     None,
                "last_study_duration": None,
                "current_goal":     None,
                "last_time":        None,
                "language":         "en",
                "pending_clarification": None,
                "previous_entities": {},
                "last_timetable_type": None,
                "recent_recommendations": [],
            }
        return self.sessions[session_id]

    # ── UPDATE ────────────────────────────────────────────────────────────────

    def update_context(self, session_id: str, intent: str, entities: dict):
        """
        Update the session context with the latest intent and entities.
        """
        ctx = self._get_or_create(session_id)
        ctx["_last_active"] = time.time()
        ctx["_turn"] += 1

        # Update intent + chain
        if intent:
            ctx["last_intent"] = intent
            chain = ctx.get("intent_chain", [])
            chain.append(intent)
            ctx["intent_chain"] = chain[-5:]  # Keep last 5

        # Update entities
        ctx["previous_entities"].update(entities)

        if entities.get("SUBJECT"):
            ctx["active_subject"] = entities["SUBJECT"]
            ctx["last_subject"]   = entities["SUBJECT"]

        if entities.get("EXAM"):
            ctx["active_exam"] = entities["EXAM"]

        if entities.get("DATE"):
            ctx["exam_date"] = entities["DATE"]

        if entities.get("TIME"):
            ctx["last_time"] = entities["TIME"]

        if entities.get("DURATION"):
            ctx["last_study_duration"] = entities["DURATION"]

        if entities.get("GOAL"):
            ctx["current_goal"] = entities["GOAL"]

        if entities.get("LANGUAGE"):
            ctx["language"] = entities["LANGUAGE"].lower()[:2]

        # Update weak subjects list (from intents)
        if intent == "weak_subject" and entities.get("SUBJECT"):
            sub = entities["SUBJECT"]
            if sub not in ctx["weak_subjects"]:
                ctx["weak_subjects"].append(sub)

        if intent == "strong_subject" and entities.get("SUBJECT"):
            sub = entities["SUBJECT"]
            if sub not in ctx["strong_subjects"]:
                ctx["strong_subjects"].append(sub)

        # Track study history in context
        if intent in ("study_session", "study_hours") and entities.get("SUBJECT"):
            session_log = {
                "subject":  entities["SUBJECT"],
                "duration": entities.get("DURATION"),
                "time":     datetime.now().isoformat(),
            }
            history = ctx.get("study_history_log", [])
            history.append(session_log)
            ctx["study_history_log"] = history[-10:]  # Keep last 10

    # ── READ ──────────────────────────────────────────────────────────────────

    def get_context(self, session_id: str) -> dict:
        """Returns the current context for a session."""
        self._clean_expired()
        return self.sessions.get(session_id, {})

    def resolve_missing_entities(self, session_id: str, current_entities: dict) -> dict:
        """
        Fills missing entities using previous context (entity carry-forward).
        Rule: only carry forward if the intent is contextually related.
        """
        ctx = self.get_context(session_id)
        if not ctx:
            return current_entities

        resolved = dict(current_entities)

        # Carry forward SUBJECT if not mentioned
        if "SUBJECT" not in resolved:
            if ctx.get("active_subject"):
                resolved["SUBJECT"] = ctx["active_subject"]

        # Carry forward EXAM if not mentioned
        if "EXAM" not in resolved:
            if ctx.get("active_exam"):
                resolved["EXAM"] = ctx["active_exam"]

        # Carry forward DATE if not mentioned
        if "DATE" not in resolved:
            if ctx.get("exam_date"):
                resolved["DATE"] = ctx["exam_date"]

        # Carry forward DIFFICULTY if not mentioned
        if "DIFFICULTY" not in resolved:
            prev = ctx.get("previous_entities", {})
            if prev.get("DIFFICULTY"):
                resolved["DIFFICULTY"] = prev["DIFFICULTY"]

        # Use last NUMBER if the user says "give me more"
        last_intent = ctx.get("last_intent", "")
        if last_intent in ("generate_questions", "generate_more_questions"):
            if "NUMBER" not in resolved and ctx.get("previous_entities", {}).get("NUMBER"):
                resolved["NUMBER"] = ctx["previous_entities"]["NUMBER"]

        return resolved

    # ── HELPERS ───────────────────────────────────────────────────────────────

    def get_weak_subjects(self, session_id: str) -> List[str]:
        """Returns weak subjects tracked during this session."""
        return self.get_context(session_id).get("weak_subjects", [])

    def get_exam_urgency(self, session_id: str) -> Optional[int]:
        """
        Returns days remaining to exam if exam_date is set,
        else None.
        """
        ctx = self.get_context(session_id)
        exam_date_str = ctx.get("exam_date")
        if not exam_date_str:
            return None
        try:
            exam_date = datetime.fromisoformat(str(exam_date_str))
            return max(0, (exam_date - datetime.now()).days)
        except Exception:
            return None

    def set_pending_clarification(self, session_id: str, clarification_topic: str):
        """Mark that we're waiting for a clarification response."""
        ctx = self._get_or_create(session_id)
        ctx["pending_clarification"] = clarification_topic

    def clear_clarification(self, session_id: str):
        """Clear the pending clarification state."""
        ctx = self._get_or_create(session_id)
        ctx["pending_clarification"] = None

    def get_session_summary(self, session_id: str) -> str:
        """Returns a human-readable summary of the session context."""
        ctx = self.get_context(session_id)
        if not ctx:
            return "No session context."
        parts = []
        if ctx.get("active_exam"):
            parts.append(f"Exam: {ctx['active_exam']}")
        if ctx.get("exam_date"):
            parts.append(f"Exam date: {ctx['exam_date']}")
        if ctx.get("active_subject"):
            parts.append(f"Active subject: {ctx['active_subject']}")
        if ctx.get("weak_subjects"):
            parts.append(f"Weak subjects: {', '.join(ctx['weak_subjects'])}")
        if ctx.get("current_goal"):
            parts.append(f"Goal: {ctx['current_goal']}")
        if ctx.get("last_study_duration"):
            parts.append(f"Last study duration: {ctx['last_study_duration']} hrs")
        return " | ".join(parts) if parts else "Fresh session"

    def clear_session(self, session_id: str):
        """Clear a session (on logout or explicit reset)."""
        if session_id in self.sessions:
            del self.sessions[session_id]

    def get_all_sessions_count(self) -> int:
        self._clean_expired()
        return len(self.sessions)
