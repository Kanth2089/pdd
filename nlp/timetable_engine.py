class TimetableEngine:
    def __init__(self):
        pass
        
    def process_intent(self, intent, context):
        if intent == "study_timetable" or intent == "show_timetable":
            return {
                "text": "Opening your study timetable...",
                "action": "open_timetable",
                "navigation": "timetable.html"
            }
        elif intent == "create_timetable":
            return {
                "text": "Let's create a new study timetable for you.",
                "action": "create_timetable",
                "navigation": "timetable.html#create"
            }
        return None
