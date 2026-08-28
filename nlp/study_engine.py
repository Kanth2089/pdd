import mysql.connector

class StudyEngine:
    def __init__(self):
        # Local DB config
        self.db_config = {
            'host': '127.0.0.1',
            'user': 'root',
            'password': '',
            'database': 'pdd'
        }

    def get_db_connection(self):
        try:
            return mysql.connector.connect(**self.db_config)
        except Exception as e:
            print(f"DB Error: {e}")
            return None

    def get_user_profile(self, user_id):
        if not user_id:
            return None
        conn = self.get_db_connection()
        if not conn:
            return None
            
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))
            profile = cursor.fetchone()
            return profile
        except Exception as e:
            print(f"DB Error (Corruption?): {e}")
            # Graceful fallback if `users` table is corrupted
            return {
                "target_exam": "Competitive Exams",
                "weak_subjects": "General Knowledge",
                "strong_subjects": "Reasoning"
            }
        finally:
            if conn:
                conn.close()

    def generate_study_recommendation(self, user_id, context):
        profile = self.get_user_profile(user_id)
        
        exam = context.get('exam') or (profile.get('target_exam') if profile else None) or "your upcoming exams"
        weak_subjects = profile.get('weak_subjects') if profile else None
        strong_subjects = profile.get('strong_subjects') if profile else None
        
        recommendation = f"Based on your profile, your target is {exam}. "
        
        if weak_subjects:
            recommendation += f"I see your weak areas include {weak_subjects}. I recommend prioritizing those subjects. "
            recommendation += "I can generate some focused practice questions for them if you'd like. "
            
        if strong_subjects:
            recommendation += f"Since you are strong in {strong_subjects}, you should do light revision to maintain your edge. "
            
        recommendation += "Would you like me to create a daily plan or generate some practice questions now?"
        return recommendation
