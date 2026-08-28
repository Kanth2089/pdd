import re
import string

class NLPPreprocessor:
    def __init__(self):
        # Basic slang and synonym normalization mapping
        self.slang_dict = {
            "gimme": "give me",
            "qns": "questions",
            "ques": "questions",
            "pls": "please",
            "plz": "please",
            "mcq": "multiple choice question",
            "mcqs": "multiple choice questions",
            "consty": "constable",
            "const": "constable",
            "prep": "preparation",
            "prob": "problem",
            "info": "information",
            "u": "you",
            "ur": "your",
            "r": "are",
            "idk": "i do not know",
            "im": "i am",
            "i'm": "i am"
        }

        # Telugu / Tamil / Hindi mappings mapping basic english letters to intents roughly
        self.lang_indicators = {
            "ivvu": "Telugu",
            "ivvandi": "Telugu",
            "prashnalu": "Telugu",
            "kodu": "Tamil",
            "kelvigal": "Tamil",
            "dijiye": "Hindi",
            "prashn": "Hindi"
        }

    def detect_language(self, text):
        """Very basic language detection based on keywords (Level 0)"""
        text_lower = text.lower()
        if any(word in text_lower for word in ["ivvu", "ivvandi", "prashnalu", "ప్రశ్నలు", "ఇవ్వండి"]):
            return "Telugu"
        elif any(word in text_lower for word in ["kodu", "kelvigal", "கேள்விகள்", "கொடு"]):
            return "Tamil"
        elif any(word in text_lower for word in ["dijiye", "prashn", "प्रश्न", "दीजिए"]):
            return "Hindi"
        return "English"

    def normalize_slang(self, text):
        words = text.split()
        normalized = []
        for word in words:
            clean_word = word.lower().strip(string.punctuation)
            if clean_word in self.slang_dict:
                normalized.append(self.slang_dict[clean_word])
            else:
                normalized.append(word)
        return " ".join(normalized)

    def extract_numbers(self, text):
        """Extracts integers from the text."""
        numbers = re.findall(r'\b\d+\b', text)
        return [int(num) for num in numbers]

    def clean_text(self, text):
        """
        Level 0 Preprocessing Pipeline:
        - Lowercase
        - Remove special chars (keep numbers and words)
        - Normalize Slang/Synonyms
        - Basic spell fix (implicit in slang dict for common errors)
        - Extra whitespace removal
        """
        if not isinstance(text, str):
            return ""
            
        # Lowercase
        text = text.lower()
        
        # Normalize Slang
        text = self.normalize_slang(text)
        
        # Remove special characters but keep letters, numbers, and basic punctuation
        text = re.sub(r'[^a-z0-9\s\?]', '', text)
        
        # Remove extra whitespace
        text = re.sub(r'\s+', ' ', text).strip()
        
        return text

    def preprocess(self, text):
        return {
            "original_text": text,
            "clean_text": self.clean_text(text),
            "numbers": self.extract_numbers(text),
            "detected_language": self.detect_language(text)
        }

if __name__ == "__main__":
    preprocessor = NLPPreprocessor()
    test_str = "gimme 20 police qns pls !!"
    print(f"Original: {test_str}")
    print(f"Preprocessed: {preprocessor.preprocess(test_str)}")
