"""
StudyTime AI — Profile Engine (Level 4)
Loads actual user profile from MySQL (pdd database).
Never fabricates user data.
"""

import logging
from typing import Dict, List, Optional
from .db_config import get_db_connection

logger = logging.getLogger(__name__)

# Cache TTL: 5 minutes (avoid excessive DB reads)
PROFILE_CACHE: Dict[int, dict] = {}
PROFILE_CACHE_TIME: Dict[int, float] = {}
CACHE_TTL = 300  # seconds


class ProfileEngine:
    """
    Loads and caches user profile data from the pdd MySQL database.
    Uses actual stored data only — never invents user information.
    """

    def __init__(self, db_conn=None):
        self.db = db_conn  # Optional shared connection

    def get_profile(self, user_id: int) -> dict:
        """
        Returns the full profile dict for a user.
        Falls back to empty profile if DB is unavailable.
        """
        import time
        now = time.time()

        # Return from cache if fresh
        if user_id in PROFILE_CACHE and (now - PROFILE_CACHE_TIME.get(user_id, 0)) < CACHE_TTL:
            return PROFILE_CACHE[user_id]

        profile = self._load_from_db(user_id)
        PROFILE_CACHE[user_id] = profile
        PROFILE_CACHE_TIME[user_id] = now
        return profile

    def _load_from_db(self, user_id: int) -> dict:
        """Load profile data from MySQL pdd database."""
        profile = {
            "user_id":           user_id,
            "username":          "Student",
            "email":             "",
            "education":         "",
            "course":            "",
            "college":           "",
            "year":              "",
            "target_exam":       "",
            "exam_date":         None,
            "daily_available_hours": 4.0,
            "preferred_study_time": "morning",
            "language":          "en",
            "weak_subjects":     [],
            "strong_subjects":   [],
            "avg_accuracy":      0,
            "study_streak":      0,
            "total_study_hours": 0,
            "exam_attempts":     [],
            "recent_sessions":   [],
            "goals":             [],
            "notification_pref": True,
        }

        conn = None
        try:
            conn = get_db_connection()
            if not conn:
                logger.warning(f"DB unavailable — returning empty profile for user {user_id}")
                return profile

            cursor = conn.cursor(dictionary=True)

            # 1. Basic user info
            cursor.execute(
                "SELECT username, email FROM users WHERE id = %s",
                (user_id,)
            )
            user = cursor.fetchone()
            if user:
                profile["username"] = user.get("username", "Student")
                profile["email"]    = user.get("email", "")

            # 2. User profile details (if profile table exists)
            try:
                cursor.execute("""
                    SELECT education, course, college, year, target_exam,
                           exam_date, daily_hours, preferred_time, language
                    FROM user_profiles
                    WHERE user_id = %s
                """, (user_id,))
                prof = cursor.fetchone()
                if prof:
                    profile["education"]             = prof.get("education", "")
                    profile["course"]                = prof.get("course", "")
                    profile["college"]               = prof.get("college", "")
                    profile["year"]                  = prof.get("year", "")
                    profile["target_exam"]           = prof.get("target_exam", "")
                    profile["exam_date"]             = prof.get("exam_date")
                    profile["daily_available_hours"] = float(prof.get("daily_hours") or 4)
                    profile["preferred_study_time"]  = prof.get("preferred_time", "morning")
                    profile["language"]              = prof.get("language", "en")
            except Exception:
                pass  # Table may not exist yet

            # 3. Exam performance — identify weak / strong subjects
            try:
                cursor.execute("""
                    SELECT subject,
                           AVG(score) as avg_score,
                           SUM(total_questions) as total_q,
                           COUNT(*) as attempt_count
                    FROM exam_attempts
                    WHERE user_id = %s
                    GROUP BY subject
                """, (user_id,))
                attempts = cursor.fetchall()
                profile["exam_attempts"] = [dict(a) for a in attempts]

                weak_subjects   = []
                strong_subjects = []
                total_score     = 0
                total_q         = 0

                for row in attempts:
                    avg  = float(row.get("avg_score") or 0)
                    tq   = int(row.get("total_q") or 0)
                    total_score += avg * tq
                    total_q     += tq
                    if avg < 50:
                        weak_subjects.append(row["subject"])
                    elif avg >= 75:
                        strong_subjects.append(row["subject"])

                if total_q > 0:
                    profile["avg_accuracy"] = round(total_score / total_q, 1)

                profile["weak_subjects"]   = weak_subjects
                profile["strong_subjects"] = strong_subjects
            except Exception:
                pass

            # 4. Study streak and hours (from study_sessions table if exists)
            try:
                cursor.execute("""
                    SELECT COUNT(DISTINCT DATE(created_at)) as streak,
                           SUM(duration_minutes)/60 as total_hours
                    FROM study_sessions
                    WHERE user_id = %s
                    AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
                """, (user_id,))
                streak_row = cursor.fetchone()
                if streak_row:
                    profile["study_streak"]      = int(streak_row.get("streak") or 0)
                    profile["total_study_hours"] = round(float(streak_row.get("total_hours") or 0), 1)
            except Exception:
                pass

            # 5. Recent sessions
            try:
                cursor.execute("""
                    SELECT subject, duration_minutes, created_at
                    FROM study_sessions
                    WHERE user_id = %s
                    ORDER BY created_at DESC
                    LIMIT 10
                """, (user_id,))
                sessions = cursor.fetchall()
                profile["recent_sessions"] = [dict(s) for s in sessions]
            except Exception:
                pass

            cursor.close()

        except Exception as e:
            logger.error(f"ProfileEngine DB error for user {user_id}: {e}")
        finally:
            if conn:
                try:
                    conn.close()
                except Exception:
                    pass

        return profile

    def get_username(self, user_id: int) -> str:
        return self.get_profile(user_id).get("username", "Student")

    def get_weak_subjects(self, user_id: int) -> List[str]:
        return self.get_profile(user_id).get("weak_subjects", [])

    def get_exam_date(self, user_id: int):
        return self.get_profile(user_id).get("exam_date")

    def get_daily_hours(self, user_id: int) -> float:
        return float(self.get_profile(user_id).get("daily_available_hours", 4))

    def get_target_exam(self, user_id: int) -> str:
        return self.get_profile(user_id).get("target_exam", "")

    def invalidate_cache(self, user_id: int):
        """Force reload on next get_profile call."""
        PROFILE_CACHE.pop(user_id, None)
        PROFILE_CACHE_TIME.pop(user_id, None)
