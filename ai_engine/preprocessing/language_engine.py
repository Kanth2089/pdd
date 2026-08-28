"""
StudyTime AI — Language Detection Engine (Level 0)
Detects the language of the input text and returns
the detected language code + normalized English equivalent.
Fully offline — no external API.
"""

import re
from typing import Dict

# Unicode block ranges
TELUGU_RANGE = re.compile(r'[\u0C00-\u0C7F]')
HINDI_RANGE  = re.compile(r'[\u0900-\u097F]')
TAMIL_RANGE  = re.compile(r'[\u0B80-\u0BFF]')
KANNADA_RANGE = re.compile(r'[\u0C80-\u0CFF]')

# Romanized Telugu keywords (Tenglish)
TELUGU_ROMANIZED_KEYWORDS = {
    "undhi", "undi", "cheyyi", "ivvu", "kavali", "chupinchu", "chadavali",
    "naaku", "naku", "nenu", "repu", "ee roju", "antha", "chala",
    "ekkuva", "takkuva", "artham", "manchi", "bagundi", "kaadu",
    "telugu", "andhra", "telangana", "tspsc", "appsc"
}

# Romanized Hindi keywords (Hinglish)
HINDI_ROMANIZED_KEYWORDS = {
    "kal", "aaj", "kya", "karo", "chahiye", "padhna", "mujhe",
    "samajh", "nahi", "banao", "dekho", "bhai", "yaar", "accha",
    "bilkul", "taiyari", "hindi", "hindustani"
}

# Romanized Tamil keywords
TAMIL_ROMANIZED_KEYWORDS = {
    "enna", "paaru", "pannu", "kodu", "padikanum", "puriyavillai",
    "vanakkam", "nandri", "enakku", "solla", "tamil", "tamilnadu"
}


class LanguageEngine:
    """
    Detects language from text and provides a language-aware summary.

    Returned language codes:
    - "en"    — English only
    - "te"    — Telugu script
    - "hi"    — Hindi/Devanagari script
    - "ta"    — Tamil script
    - "te-en" — Romanized Telugu mixed with English (Tenglish)
    - "hi-en" — Romanized Hindi mixed with English (Hinglish)
    - "ta-en" — Romanized Tamil mixed with English (Tanglish)
    - "multi" — Multiple languages detected
    """

    def detect(self, text: str) -> Dict[str, str]:
        """
        Detect the language of the input.
        Returns: { 'language': code, 'language_name': name, 'script': bool }
        """
        result = {
            "language": "en",
            "language_name": "English",
            "has_native_script": False,
            "mixed": False,
        }

        # 1. Check for native scripts
        has_telugu = bool(TELUGU_RANGE.search(text))
        has_hindi  = bool(HINDI_RANGE.search(text))
        has_tamil  = bool(TAMIL_RANGE.search(text))
        has_kannada = bool(KANNADA_RANGE.search(text))

        native_detected = sum([has_telugu, has_hindi, has_tamil, has_kannada])

        if native_detected > 1:
            result["language"] = "multi"
            result["language_name"] = "Multi-language"
            result["has_native_script"] = True
            return result

        if has_telugu:
            result["language"] = "te"
            result["language_name"] = "Telugu"
            result["has_native_script"] = True
            return result

        if has_hindi:
            result["language"] = "hi"
            result["language_name"] = "Hindi"
            result["has_native_script"] = True
            return result

        if has_tamil:
            result["language"] = "ta"
            result["language_name"] = "Tamil"
            result["has_native_script"] = True
            return result

        # 2. Check for Romanized mixed language
        text_lower = text.lower()
        words = set(re.findall(r'\b\w+\b', text_lower))

        telugu_score = len(words & TELUGU_ROMANIZED_KEYWORDS)
        hindi_score  = len(words & HINDI_ROMANIZED_KEYWORDS)
        tamil_score  = len(words & TAMIL_ROMANIZED_KEYWORDS)

        max_score = max(telugu_score, hindi_score, tamil_score)

        if max_score >= 1:
            result["mixed"] = True
            if telugu_score == max_score and telugu_score >= hindi_score and telugu_score >= tamil_score:
                result["language"] = "te-en"
                result["language_name"] = "Telugu-English (Tenglish)"
            elif hindi_score == max_score and hindi_score >= telugu_score and hindi_score >= tamil_score:
                result["language"] = "hi-en"
                result["language_name"] = "Hindi-English (Hinglish)"
            elif tamil_score == max_score:
                result["language"] = "ta-en"
                result["language_name"] = "Tamil-English (Tanglish)"

        return result

    def get_response_language(self, user_language_pref: str, detected: dict) -> str:
        """
        Determine what language to respond in.
        Priority: user preference > detected language > English
        """
        if user_language_pref and user_language_pref.lower() not in ("en", "english", ""):
            return user_language_pref.lower()

        lang = detected.get("language", "en")
        if lang in ("te", "te-en"):
            return "te"
        if lang in ("hi", "hi-en"):
            return "hi"
        if lang in ("ta", "ta-en"):
            return "ta"
        return "en"

    def get_response_note(self, detected: dict) -> str:
        """
        Returns a language-awareness note for logging.
        """
        lang = detected.get("language", "en")
        if lang == "en":
            return ""
        name = detected.get("language_name", "")
        return f"[Language detected: {name}]"


# Response templates for multilingual support
MULTILINGUAL_RESPONSES = {
    "greeting": {
        "en": "Hello! How can I help you with your studies today?",
        "te": "నమస్కారం! నేను మీకు చదువులో ఎలా సహాయపడగలను?",
        "hi": "नमस्ते! मैं आपकी पढ़ाई में कैसे मदद कर सकता हूँ?",
        "ta": "வணக்கம்! நான் உங்கள் படிப்பில் எப்படி உதவ முடியும்?",
    },
    "fallback": {
        "en": "I didn't understand that completely. Could you rephrase?",
        "te": "నేను అర్థం చేసుకోలేదు. దయచేసి మళ్ళీ అడగండి.",
        "hi": "मैं समझ नहीं पाया। कृपया दोबारा पूछें।",
        "ta": "என்னால் புரியவில்லை. மீண்டும் கேட்கவும்.",
    },
    "motivation": {
        "en": "You can do it! Consistency is the key to success. Keep going!",
        "te": "మీరు చేయగలరు! నిలకడగా చదవడం విజయానికి తాళం చెవి. ముందుకు వెళ్ళండి!",
        "hi": "आप कर सकते हैं! नियमित पढ़ाई ही सफलता की चाबी है।",
        "ta": "நீங்கள் செய்ய முடியும்! தொடர்ந்து முயற்சி செய்யுங்கள்!",
    },
}


def get_multilingual_response(intent_key: str, language: str) -> str:
    """Returns a response in the target language, falling back to English."""
    responses = MULTILINGUAL_RESPONSES.get(intent_key, {})
    return responses.get(language, responses.get("en", ""))


# Singleton
_engine_instance = None

def get_language_engine() -> LanguageEngine:
    global _engine_instance
    if _engine_instance is None:
        _engine_instance = LanguageEngine()
    return _engine_instance


if __name__ == "__main__":
    engine = LanguageEngine()
    tests = [
        "naaku maths weak undhi timetable ivvu",
        "kal exam hai timetable bana do",
        "enna padikanum today",
        "hello give me physics questions",
        "నాకు మాథ్స్ టైమ్‌టేబుల్ ఇవ్వు",
    ]
    for t in tests:
        result = engine.detect(t)
        print(f"  Text: {t}")
        print(f"  Lang: {result['language']} ({result['language_name']})\n")
