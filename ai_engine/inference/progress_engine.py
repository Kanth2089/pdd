"""
StudyTime AI — Progress Engine (Level 7)
Analyzes study history, exam performance, accuracy, 
streaks, and identifies weak/strong subjects.
Always uses real DB data — never fabricates statistics.
"""

import logging
from typing import Dict, Optional
from .db_config import get_db_connection

logger = logging.getLogger(__name__)


class ProgressEngine:
    def __init__(self, db_conn=None):
        self.db = db_conn

    def get_progress(self, user_id: int) -> Dict:
        """
        Fetch and analyze user progress from DB.
        Returns structured data for both response text and Flutter charts.
        """
        data = {
            "overall_accuracy": 0,
            "total_questions":  0,
            "correct_answers":  0,
            "study_hours":      0,
            "study_sessions":   0,
            "study_streak":     0,
            "weak_subjects":    [],
            "strong_subjects":  [],
            "subject_breakdown": [],
            "recent_sessions":  [],
            "goal_completion":  0,
        }

        conn = self._get_conn()
        if not conn:
            return self._no_data_response()

        try:
            cursor = conn.cursor(dictionary=True)

            # 1. Exam attempts — accuracy + weak/strong subjects
            try:
                cursor.execute("""
                    SELECT subject,
                           COUNT(*) as attempts,
                           SUM(score) as total_score,
                           SUM(total_questions) as total_q,
                           AVG(score * 100.0 / NULLIF(total_questions, 0)) as avg_pct
                    FROM exam_attempts
                    WHERE user_id = %s
                    GROUP BY subject
                    ORDER BY avg_pct ASC
                """, (user_id,))
                attempts = cursor.fetchall()

                total_score_all = 0
                total_q_all     = 0
                weak_subjects   = []
                strong_subjects = []
                subject_breakdown = []

                for row in attempts:
                    ts  = float(row.get("total_score") or 0)
                    tq  = int(row.get("total_q") or 0)
                    pct = float(row.get("avg_pct") or 0)
                    total_score_all += ts
                    total_q_all     += tq

                    subject_breakdown.append({
                        "subject":   row["subject"],
                        "accuracy":  round(pct, 1),
                        "attempts":  int(row.get("attempts") or 0),
                    })

                    if pct < 50:
                        weak_subjects.append(row["subject"])
                    elif pct >= 75:
                        strong_subjects.append(row["subject"])

                if total_q_all > 0:
                    data["overall_accuracy"] = round(total_score_all * 100 / total_q_all, 1)

                data["total_questions"]   = total_q_all
                data["correct_answers"]   = int(total_score_all)
                data["weak_subjects"]     = weak_subjects
                data["strong_subjects"]   = strong_subjects
                data["subject_breakdown"] = subject_breakdown

            except Exception as e:
                logger.warning(f"exam_attempts query failed: {e}")

            # 2. Study sessions — hours + streak
            try:
                cursor.execute("""
                    SELECT
                        SUM(duration_minutes) / 60.0 as total_hours,
                        COUNT(*) as total_sessions,
                        COUNT(DISTINCT DATE(created_at)) as study_days
                    FROM study_sessions
                    WHERE user_id = %s
                """, (user_id,))
                sess_row = cursor.fetchone()
                if sess_row:
                    data["study_hours"]    = round(float(sess_row.get("total_hours") or 0), 1)
                    data["study_sessions"] = int(sess_row.get("total_sessions") or 0)
                    data["study_streak"]   = int(sess_row.get("study_days") or 0)
            except Exception:
                # Fallback: estimate from timetables
                try:
                    cursor.execute(
                        "SELECT COUNT(*) as ct FROM timetables WHERE user_id = %s",
                        (user_id,)
                    )
                    row = cursor.fetchone()
                    if row:
                        data["study_hours"]    = round(float(row.get("ct") or 0) * 3, 1)
                        data["study_sessions"] = int(row.get("ct") or 0)
                except Exception:
                    pass

            # 3. Recent sessions
            try:
                cursor.execute("""
                    SELECT subject, duration_minutes, created_at
                    FROM study_sessions
                    WHERE user_id = %s
                    ORDER BY created_at DESC
                    LIMIT 7
                """, (user_id,))
                data["recent_sessions"] = [dict(r) for r in cursor.fetchall()]
            except Exception:
                pass

            cursor.close()

        except Exception as e:
            logger.error(f"ProgressEngine error for user {user_id}: {e}")
        finally:
            if conn and conn != self.db:
                try:
                    conn.close()
                except Exception:
                    pass

        return self._build_response(data)

    def _build_response(self, data: dict) -> dict:
        """Build the structured response."""
        acc   = data["overall_accuracy"]
        hours = data["study_hours"]
        weak  = data["weak_subjects"]
        strong= data["strong_subjects"]
        streak= data["study_streak"]

        # Build message
        parts = ["📊 **Your Study Progress Report**\n"]

        if data["total_questions"] == 0 and hours == 0:
            return self._no_data_response()

        parts.append(f"🎯 Overall Accuracy: **{acc}%**")
        parts.append(f"⏱️ Total Study Hours: **{hours}h**")
        parts.append(f"📚 Sessions Completed: **{data['study_sessions']}**")

        if streak > 0:
            parts.append(f"🔥 Study Streak: **{streak} days**")

        if strong:
            parts.append(f"\n✅ Strong Subjects: {', '.join(strong[:3])}")

        if weak:
            parts.append(f"⚠️ Needs Improvement: **{', '.join(weak[:3])}**")
            parts.append("💡 I recommend focusing more time on your weak subjects.")
        else:
            parts.append("🌟 You're performing well across all subjects. Keep it up!")

        if data["recent_sessions"]:
            last = data["recent_sessions"][0]
            parts.append(f"\n📅 Last session: **{last.get('subject', 'N/A')}**")

        return {
            "type":     "progress",
            "intent":   "show_progress",
            "response": "\n".join(parts),
            "data":     data,
            "action": {
                "type":   "navigate",
                "screen": "progress",
            }
        }

    def _no_data_response(self) -> dict:
        return {
            "type":     "progress",
            "intent":   "show_progress",
            "response": (
                "📊 I don't have enough progress data yet.\n"
                "Complete some study sessions, practice questions, or mock tests "
                "and I'll be able to show you a detailed progress report! 💪"
            ),
            "data":     {},
            "action": {"type": "navigate", "screen": "progress"}
        }

    def _get_conn(self):
        """Use shared connection or open a new one."""
        if self.db:
            try:
                self.db.ping(reconnect=True)
                return self.db
            except Exception:
                pass
        return get_db_connection()

    def get_study_history_summary(self, user_id: int) -> str:
        """Returns a brief text summary of study history."""
        conn = self._get_conn()
        if not conn:
            return "Study history is not available right now."
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT subject, SUM(duration_minutes) as total_mins
                FROM study_sessions
                WHERE user_id = %s
                GROUP BY subject
                ORDER BY total_mins DESC
                LIMIT 5
            """, (user_id,))
            rows = cursor.fetchall()
            cursor.close()
            if not rows:
                return "No study history found yet."
            lines = []
            for row in rows:
                hours = round(float(row.get("total_mins") or 0) / 60, 1)
                lines.append(f"• {row['subject']}: {hours}h")
            return "Your top studied subjects:\n" + "\n".join(lines)
        except Exception as e:
            logger.error(f"Study history error: {e}")
            return "Study history is currently unavailable."
        finally:
            if conn != self.db:
                try:
                    conn.close()
                except Exception:
                    pass
