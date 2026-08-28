import re
from preprocessing import NLPPreprocessor

class EntityExtractor:
    def __init__(self):
        self.preprocessor = NLPPreprocessor()
        
        self.exams = ["Police SI", "Police Constable", "Police", "Railway", "Banking", "Groups", "Group 1", "Group 2", "UPSC", "SSC", "Competitive Exam", "RRB", "IBPS"]
        self.subjects = ["General Knowledge", "General Science", "Indian History", "Indian Geography", "Indian Polity", "Indian Constitution", "Indian Economy", "Current Affairs", "Reasoning", "Quantitative Aptitude", "English", "Computer Knowledge", "Mathematics", "Aptitude"]
        self.difficulties = ["easy", "medium", "hard", "very hard", "difficult", "tough", "simple"]

        # Map alternatives to standard formats
        self.diff_map = {
            "easy": "Easy", "simple": "Easy",
            "medium": "Medium",
            "hard": "Hard", "difficult": "Hard", "tough": "Hard",
            "very hard": "Very Hard"
        }

    def _extract_exact_match(self, text, entity_list):
        text_lower = text.lower()
        # Sort by length descending to match longest phrases first (e.g., "Police SI" before "Police")
        sorted_entities = sorted(entity_list, key=len, reverse=True)
        for entity in sorted_entities:
            if entity.lower() in text_lower:
                return entity
        return None

    def _extract_difficulty(self, text):
        text_lower = text.lower()
        for diff in self.difficulties:
            if diff in text_lower:
                return self.diff_map[diff]
        return None

    def _extract_quantity(self, text):
        # Allow numbers to represent quantity
        numbers = self.preprocessor.extract_numbers(text)
        if numbers:
            return numbers[0]
        return None
        
    def _extract_time(self, text):
        text_lower = text.lower()
        times = ["today", "tomorrow", "yesterday", "next week", "next month", "monday", "tuesday"]
        for t in times:
            if t in text_lower:
                return t
        return None

    def extract_entities(self, text):
        """Extract all known entities from a text string."""
        return {
            "exam": self._extract_exact_match(text, self.exams),
            "subject": self._extract_exact_match(text, self.subjects),
            "difficulty": self._extract_difficulty(text),
            "quantity": self._extract_quantity(text),
            "language": self.preprocessor.detect_language(text),
            "time": self._extract_time(text)
        }

if __name__ == "__main__":
    extractor = EntityExtractor()
    test_str = "Give me 75 hard Police SI reasoning questions today"
    print(f"Original: {test_str}")
    print(f"Entities: {extractor.extract_entities(test_str)}")
