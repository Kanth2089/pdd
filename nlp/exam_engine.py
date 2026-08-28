class ExamEngine:
    def __init__(self):
        self.exam_category_map = {
            "Police": "police",
            "Police SI": "police",
            "Railway": "railway",
            "Banking": "banking",
            "Groups": "groups",
            "UPSC": "upsc",
            "SSC": "ssc"
        }
        
    def process_intent(self, intent, context):
        if intent == "app_navigation":
            exam = context.get('exam')
            if exam:
                cat = self.exam_category_map.get(exam, "general")
                return {
                    "text": f"Opening {exam} exams...",
                    "action": "open_exam",
                    "category": cat,
                    "navigation": f"exams.html?category={cat}"
                }
            return {
                "text": "Opening exams dashboard...",
                "action": "open_exams",
                "navigation": "exams.html"
            }
        elif intent == "books":
            return {
                "text": "Opening study materials and books...",
                "action": "open_books",
                "navigation": "books.html"
            }
        elif intent == "mock_test":
            exam = context.get('exam', 'general')
            return {
                "text": f"Starting mock test for {exam}...",
                "action": "start_mock",
                "category": self.exam_category_map.get(exam, 'general')
            }
        elif intent == "profile":
            return {
                "text": "Opening your profile...",
                "action": "open_profile",
                "navigation": "profile.php"
            }
        return None
