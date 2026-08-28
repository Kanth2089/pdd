"""
StudyTime AI — Navigation Engine (Level 9)
Converts navigation intents into structured Flutter deep-link actions.
"""

from typing import Optional, Dict

# ── SCREEN ROUTING TABLE ──────────────────────────────────────────────────────
# Maps intent → Flutter route/action
NAVIGATION_MAP = {
    # Main screens
    "open_dashboard":      {"screen": "dashboard",   "route": "/dashboard",   "title": "Dashboard"},
    "open_timetable":      {"screen": "timetable",   "route": "/timetable",   "title": "Timetable"},
    "view_timetable":      {"screen": "timetable",   "route": "/timetable",   "title": "Timetable"},
    "open_exams":          {"screen": "exams",        "route": "/exams",        "title": "Exams & MCQs"},
    "open_books":          {"screen": "books",        "route": "/books",        "title": "Books"},
    "open_books_nav":      {"screen": "books",        "route": "/books",        "title": "Books"},
    "open_progress":       {"screen": "progress",     "route": "/progress",     "title": "Progress"},
    "open_profile":        {"screen": "profile",      "route": "/profile",      "title": "Profile"},
    "open_profile_nav":    {"screen": "profile",      "route": "/profile",      "title": "Profile"},
    "open_settings":       {"screen": "settings",     "route": "/settings",     "title": "Settings"},
    "open_settings_nav":   {"screen": "settings",     "route": "/settings",     "title": "Settings"},
    "profile":             {"screen": "profile",      "route": "/profile",      "title": "Profile"},
    "settings":            {"screen": "settings",     "route": "/settings",     "title": "Settings"},

    # Timer actions
    "start_timer":         {"action": "start_timer",  "screen": "timer",        "title": "Study Timer"},
    "stop_timer":          {"action": "stop_timer",   "screen": "timer",        "title": "Stop Timer"},
    "resume_timer":        {"action": "resume_timer", "screen": "timer",        "title": "Resume Timer"},
    "focus_mode":          {"action": "focus_mode",   "screen": "focus",        "title": "Focus Mode"},
    "pomodoro":            {"action": "start_timer",  "screen": "timer",        "title": "Pomodoro Timer", "extra": {"mode": "pomodoro"}},

    # Timetable operations (Removed generation intents so they hit Timetable engine)
    "delete_timetable":    {"action": "delete_timetable", "screen": "timetable", "title": "Delete Timetable"},
    "daily_schedule":      {"screen": "timetable",   "route": "/timetable",    "title": "Today's Schedule", "extra": {"filter": "today"}},
    "weekly_schedule":     {"screen": "timetable",   "route": "/timetable",    "title": "Weekly Schedule", "extra": {"filter": "week"}},
    "monthly_schedule":    {"screen": "timetable",   "route": "/timetable",    "title": "Monthly Plan",    "extra": {"filter": "month"}},

    # Practice / MCQ (Removed from here so they hit the MCQ engine)

    # Progress
    "show_progress":       {"screen": "progress",    "route": "/progress",     "title": "Progress Report"},
    "study_history":       {"screen": "progress",    "route": "/progress",     "title": "Study History", "extra": {"tab": "history"}},
    "marks":               {"screen": "progress",    "route": "/progress",     "title": "My Marks"},
    "score":               {"screen": "progress",    "route": "/progress",     "title": "My Scores"},
    "accuracy":            {"screen": "progress",    "route": "/progress",     "title": "Accuracy"},
    "performance":         {"screen": "progress",    "route": "/progress",     "title": "Performance"},

    # Study sessions
    "start_study_session_nav": {"action": "start_session", "screen": "timetable", "title": "Study Session"},

    # Language
    "language_change":     {"action": "change_language", "screen": "settings",  "title": "Language Settings"},

    # Books
    "books_by_exam":       {"action": "filter_books", "screen": "books",       "title": "Books by Exam"},
    "books_by_subject":    {"action": "filter_books", "screen": "books",       "title": "Books by Subject"},
}

# Intent prefixes that always indicate navigation
NAVIGATION_PREFIXES = [
    "open_", "navigation_", "open ", "go to ", "navigate to ",
    "show my ", "view ", "display "
]

# Conversational messages for navigation responses
NAV_MESSAGES = {
    "timetable":    "Opening your Timetable now! 📅",
    "exams":        "Opening Exams & Practice section! 📝",
    "books":        "Opening your Books & Study Materials! 📚",
    "progress":     "Opening your Progress Report! 📊",
    "profile":      "Opening your Profile! 👤",
    "settings":     "Opening App Settings! ⚙️",
    "dashboard":    "Taking you to the Dashboard! 🏠",
    "timer":        "Starting your Study Timer! ⏱️",
    "focus":        "Entering Focus Mode — all distractions blocked! 🎯",
    "default":      "Navigating you there now! ➡️",
}


class NavigationEngine:
    """
    Converts AI intents into structured navigation commands for Flutter.
    """

    def get_navigation_action(
        self,
        intent: str,
        entities: dict = None,
        confidence: float = 1.0
    ) -> Optional[Dict]:
        """
        Returns a structured navigation action for Flutter,
        or None if the intent is not a navigation intent.
        """
        entities = entities or {}

        nav_data = NAVIGATION_MAP.get(intent)
        if not nav_data:
            return None

        screen   = nav_data.get("screen", "dashboard")
        action   = nav_data.get("action", "navigate")
        title    = nav_data.get("title", "")
        route    = nav_data.get("route", f"/{screen}")
        extra    = dict(nav_data.get("extra", {}))

        # Inject entities into extra
        if entities.get("SUBJECT"):
            extra["subject"] = entities["SUBJECT"]
        if entities.get("EXAM"):
            extra["exam"] = entities["EXAM"]
        if entities.get("NUMBER"):
            extra["count"] = entities["NUMBER"]
        if entities.get("DIFFICULTY"):
            extra["difficulty"] = entities["DIFFICULTY"]
        if entities.get("TIME"):
            extra["time_filter"] = entities["TIME"]

        # Compose message
        message = NAV_MESSAGES.get(screen, NAV_MESSAGES["default"])
        if entities.get("SUBJECT"):
            message += f" Filtering for {entities['SUBJECT']}."
        if entities.get("EXAM"):
            message += f" Showing {entities['EXAM']} content."

        return {
            "type":       "navigation",
            "intent":     intent,
            "confidence": round(confidence, 4),
            "response":   message,
            "action": {
                "type":   action,
                "screen": screen,
                "route":  route,
                "title":  title,
                "params": extra,
            }
        }

    def is_navigation_intent(self, intent: str) -> bool:
        """Returns True if the intent is purely navigational."""
        return intent in NAVIGATION_MAP

    def get_structured_command(
        self, intent: str, entities: dict, confidence: float
    ) -> Dict:
        """
        Produces the standard StudyTime AI command JSON.
        Used for Flutter to understand what action to take.
        """
        nav = self.get_navigation_action(intent, entities, confidence)
        if nav:
            return nav

        # Fallback structured command (non-navigation)
        return {
            "type":       "command",
            "intent":     intent,
            "confidence": round(confidence, 4),
            "entities":   entities,
            "action":     None,
        }

    def get_available_commands(self) -> list:
        """Returns a list of all available navigation commands."""
        return [
            {
                "intent":  k,
                "screen":  v.get("screen", ""),
                "title":   v.get("title", ""),
            }
            for k, v in NAVIGATION_MAP.items()
        ]
