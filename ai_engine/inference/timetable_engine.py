"""
StudyTime AI — Timetable Engine (Level 5, 10)
Generates personalized, time-aware study timetables.
- Respects current time (no past time slots)
- Multi-subject support
- Pomodoro-style or standard blocks
- Considers user's daily available hours
- Factors in weak subjects and exam proximity
"""

import json
import logging
from datetime import datetime, timedelta
from typing import Optional, List, Dict

logger = logging.getLogger(__name__)


def _get_valid_start_time(for_tomorrow: bool = False) -> datetime:
    """Return a valid (future) start time for scheduling."""
    now = datetime.now()
    if for_tomorrow:
        return now.replace(hour=7, minute=0, second=0, microsecond=0) + timedelta(days=1)

    next_hour = now.hour + 1
    if next_hour >= 23:
        # Too late today — schedule for tomorrow
        return now.replace(hour=7, minute=0, second=0, microsecond=0) + timedelta(days=1)

    return now.replace(hour=next_hour, minute=0, second=0, microsecond=0)


class TimetableEngine:
    def __init__(self, db_conn=None):
        self.db = db_conn

    def generate(
        self,
        user_id: int,
        subject: Optional[str] = None,
        time_context: Optional[str] = None,
        subjects_list: Optional[List[str]] = None,
        daily_hours: float = 4.0,
        weak_subjects: Optional[List[str]] = None,
        exam_name: Optional[str] = None,
        days_to_exam: Optional[int] = None,
        mode: str = "standard"  # "standard" or "pomodoro"
    ) -> Dict:
        """
        Generate a personalized study timetable.
        Returns structured data for Flutter rendering.
        """
        # Determine scheduling window
        time_ctx_lower = (time_context or "").lower()
        is_tomorrow  = "tomorrow" in time_ctx_lower or "tmrw" in time_ctx_lower or "tmr" in time_ctx_lower
        is_next_week = "next week" in time_ctx_lower
        is_weekly    = "week" in time_ctx_lower and not is_tomorrow

        if is_next_week or is_weekly:
            return self._generate_weekly(user_id, subject, subjects_list, daily_hours, weak_subjects)

        start_time = _get_valid_start_time(for_tomorrow=is_tomorrow)
        date_label = start_time.strftime("%A, %d %B %Y") + (" (Tomorrow)" if is_tomorrow else " (Today)")

        # Determine subjects to schedule
        all_subjects = []
        if weak_subjects:
            all_subjects.extend(weak_subjects)
        if subjects_list:
            for s in subjects_list:
                if s not in all_subjects:
                    all_subjects.append(s)
        if subject and subject not in all_subjects:
            all_subjects.insert(0, subject)
        if not all_subjects:
            all_subjects = ["General Study"]

        # Limit to manageable number
        max_subjects = 4 if daily_hours >= 6 else 3 if daily_hours >= 4 else 2
        all_subjects = all_subjects[:max_subjects]

        # Generate entries
        if mode == "pomodoro":
            entries = self._generate_pomodoro(start_time, all_subjects, daily_hours)
        else:
            entries = self._generate_standard(start_time, all_subjects, daily_hours, days_to_exam)

        timetable_data = {
            "date":       date_label,
            "date_iso":   start_time.strftime("%Y-%m-%d"),
            "entries":    entries,
            "subjects":   all_subjects,
            "total_sessions": len([e for e in entries if e.get("type") == "study"]),
        }

        # Persist to DB
        self._save_timetable(user_id, timetable_data)

        # Build conversational response
        subj_str = ", ".join(s for s in all_subjects if s != "Break")
        if days_to_exam is not None and days_to_exam <= 7:
            msg = (f"⏰ Only {days_to_exam} days to your exam! "
                   f"I've created an intensive schedule for {date_label} "
                   f"prioritizing: **{subj_str}**. Every minute counts now!")
        elif weak_subjects:
            msg = (f"📅 Timetable created for {date_label}. "
                   f"I've allocated extra time to your weak subjects: "
                   f"**{', '.join(weak_subjects[:2])}**.")
        else:
            msg = (f"📅 Your study timetable for {date_label} is ready! "
                   f"Covering: **{subj_str}**. ")

        return {
            "type":     "timetable",
            "intent":   "create_timetable",
            "response": msg,
            "data":     timetable_data,
            "action": {
                "type":   "view_timetable",
                "screen": "timetable",
            }
        }

    def _generate_standard(
        self, start: datetime, subjects: list, daily_hours: float, days_to_exam: Optional[int]
    ) -> list:
        """Standard 45-min study + 15-min break blocks."""
        entries = []
        current = start
        total_minutes = daily_hours * 60
        used = 0

        # Intensify near exam
        study_min = 50 if (days_to_exam and days_to_exam <= 7) else 45
        break_min  = 10 if (days_to_exam and days_to_exam <= 7) else 15

        for sub in subjects:
            for session_num in range(1, 3):  # 2 sessions per subject max
                if used >= total_minutes or current.hour >= 22:
                    break

                topic = self._suggest_topic(sub, session_num, days_to_exam)
                entries.append({
                    "time":     current.strftime("%I:%M %p"),
                    "subject":  sub,
                    "topic":    topic,
                    "duration": f"{study_min} min",
                    "type":     "study",
                    "status":   "pending",
                })
                current += timedelta(minutes=study_min)
                used    += study_min

                if used < total_minutes and current.hour < 22:
                    entries.append({
                        "time":     current.strftime("%I:%M %p"),
                        "subject":  "Break",
                        "topic":    "Rest & Hydrate",
                        "duration": f"{break_min} min",
                        "type":     "break",
                        "status":   "pending",
                    })
                    current += timedelta(minutes=break_min)
                    used    += break_min

        return entries

    def _generate_pomodoro(self, start: datetime, subjects: list, daily_hours: float) -> list:
        """Pomodoro 25-min study + 5-min break, long break every 4 cycles."""
        entries = []
        current = start
        total_minutes = daily_hours * 60
        used = 0
        cycle = 0
        sub_idx = 0

        while used < total_minutes and current.hour < 22:
            sub = subjects[sub_idx % len(subjects)]
            entries.append({
                "time":     current.strftime("%I:%M %p"),
                "subject":  sub,
                "topic":    f"Pomodoro {cycle + 1} — {sub}",
                "duration": "25 min",
                "type":     "study",
                "status":   "pending",
            })
            current += timedelta(minutes=25)
            used    += 25
            cycle   += 1
            sub_idx += 1

            if cycle % 4 == 0:
                # Long break
                entries.append({
                    "time": current.strftime("%I:%M %p"),
                    "subject": "Long Break",
                    "topic": "Recharge — 30 min rest",
                    "duration": "30 min", "type": "break", "status": "pending",
                })
                current += timedelta(minutes=30)
                used    += 30
            elif used < total_minutes:
                entries.append({
                    "time": current.strftime("%I:%M %p"),
                    "subject": "Break",
                    "topic": "Short break",
                    "duration": "5 min", "type": "break", "status": "pending",
                })
                current += timedelta(minutes=5)
                used    += 5

        return entries

    def _generate_weekly(
        self, user_id, subject, subjects_list, daily_hours, weak_subjects
    ) -> dict:
        """Generate a 7-day weekly timetable."""
        all_subjects = []
        if weak_subjects:
            all_subjects.extend(weak_subjects)
        if subjects_list:
            for s in subjects_list:
                if s not in all_subjects:
                    all_subjects.append(s)
        if subject and subject not in all_subjects:
            all_subjects.insert(0, subject)
        if not all_subjects:
            all_subjects = ["Mathematics", "General Knowledge", "English", "Reasoning"]

        weekly_data = []
        today = datetime.now()
        day_names = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

        for i in range(7):
            day_date = today + timedelta(days=i)
            day_name = day_names[day_date.weekday()]
            day_subjects = [all_subjects[i % len(all_subjects)]]
            if i < len(all_subjects):
                day_subjects = [all_subjects[i % len(all_subjects)]]

            start = day_date.replace(hour=8, minute=0, second=0, microsecond=0)
            entries = self._generate_standard(start, day_subjects, daily_hours, None)
            weekly_data.append({
                "day":     day_name,
                "date":    day_date.strftime("%Y-%m-%d"),
                "entries": entries,
            })

        return {
            "type":     "timetable",
            "intent":   "weekly_schedule",
            "response": f"📅 Here's your 7-day study plan! Each day covers a different subject with balanced sessions.",
            "data": {
                "type":       "weekly",
                "week_start": today.strftime("%Y-%m-%d"),
                "days":       weekly_data,
            },
            "action": {"type": "view_timetable", "screen": "timetable"}
        }

    def _suggest_topic(self, subject: str, session_num: int, days_to_exam: Optional[int]) -> str:
        """Suggest an appropriate activity for the session."""
        sub_lower = subject.lower()
        if days_to_exam is not None and days_to_exam <= 3:
            return f"{subject} — Quick Revision"
        if session_num == 1:
            if any(kw in sub_lower for kw in ["math", "physics", "aptitude", "reasoning"]):
                return f"{subject} — Concept Review"
            return f"{subject} — Topic Study"
        else:
            return f"{subject} — Practice Questions"

    def _save_timetable(self, user_id: int, timetable_data: dict):
        """Persist timetable to DB."""
        if not self.db:
            return
        try:
            cursor = self.db.cursor()
            data_json = json.dumps(timetable_data)
            cursor.execute("""
                INSERT INTO timetables (user_id, timetable_data)
                VALUES (%s, %s)
                ON DUPLICATE KEY UPDATE timetable_data = %s
            """, (user_id, data_json, data_json))
            self.db.commit()
            cursor.close()
        except Exception as e:
            logger.error(f"TimetableEngine save error: {e}")

    def get_existing_timetable(self, user_id: int) -> Optional[dict]:
        """Load existing timetable from DB."""
        if not self.db:
            return None
        try:
            cursor = self.db.cursor(dictionary=True)
            cursor.execute(
                "SELECT timetable_data FROM timetables WHERE user_id = %s ORDER BY id DESC LIMIT 1",
                (user_id,)
            )
            row = cursor.fetchone()
            cursor.close()
            if row and row.get("timetable_data"):
                return json.loads(row["timetable_data"])
        except Exception as e:
            logger.error(f"TimetableEngine load error: {e}")
        return None
