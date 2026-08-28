"""
StudyTime AI — Spell Correction Module (Level 0)
100% offline rule-based spell correction for student messages.
Covers: common typos, shortforms, Indian student typing patterns.
"""

import re

# ── CUSTOM CORRECTION DICTIONARY ──────────────────────────────────────────────
CORRECTIONS = {
    # Timetable
    "timtable":       "timetable",
    "timetablee":     "timetable",
    "timetabble":     "timetable",
    "timtbl":         "timetable",
    "timtabl":        "timetable",
    "timetbl":        "timetable",
    "tme table":      "timetable",
    "time tble":      "timetable",
    "schdule":        "schedule",
    "schedul":        "schedule",
    "schedle":        "schedule",

    # Study / Questions
    "stdy":           "study",
    "stuudy":         "study",
    "stuady":         "study",
    "qustions":       "questions",
    "questins":       "questions",
    "quesions":       "questions",
    "quetions":       "questions",
    "mcq":            "mcq",
    "mcqs":           "mcqs",
    "exm":            "exam",
    "exaam":          "exam",
    "eaxm":           "exam",
    "practce":        "practice",
    "pracice":        "practice",

    # Please / Give
    "plz":            "please",
    "pls":            "please",
    "pleas":          "please",
    "gimme":          "give me",
    "givme":          "give me",
    "giv me":         "give me",

    # Show / Open / Create
    "shw":            "show",
    "shoow":          "show",
    "sho ":           "show ",
    "opn":            "open",
    "ope ":           "open ",
    "creat":          "create",
    "crete":          "create",
    "crreate":        "create",

    # Books / Progress
    "boks":           "books",
    "bucks":          "books",
    "boooks":         "books",
    "progres":        "progress",
    "progrss":        "progress",
    "progree":        "progress",

    # Mathematics and subjects
    "matths":         "maths",
    "mats ":          "maths ",
    "mathemaics":     "mathematics",
    "mathamatics":    "mathematics",
    "physcs":         "physics",
    "chemestry":      "chemistry",
    "chemstry":       "chemistry",
    "biolgy":         "biology",
    "geogrphy":       "geography",
    "histry":         "history",

    # Generate / More
    "genrate":        "generate",
    "genarate":       "generate",
    "generat ":       "generate ",
    "moree":          "more",
    "moar":           "more",

    # Common shortforms
    "tmrw":           "tomorrow",
    "tmr":            "tomorrow",
    "tmr ":           "tomorrow ",
    "ystrdy":         "yesterday",
    "lstwk":          "last week",
    "nxt":            "next",
    "wk":             "week",
    "ur":             "your",
    "u r":            "you are",
    "u":              "you",
    "r ":             "are ",
    "wanna":          "want to",
    "gonna":          "going to",
    "lemme":          "let me",
    "dunno":          "don't know",
    "kinda":          "kind of",
    "hafta":          "have to",
    "hav":            "have",
    "bcz":            "because",
    "bcoz":           "because",
    "coz":            "because",
    "cuz":            "because",
    "dont":           "don't",
    "cant":           "can't",
    "wont":           "won't",
    "im":             "i'm",
    "iam":            "i am",
    "i hv":           "i have",
    "i hav":          "i have",

    # Timer / Focus
    "timr":           "timer",
    "focuse":         "focus",
    "pomodro":        "pomodoro",
    "pomadoro":       "pomodoro",
    "pomdoro":        "pomodoro",

    # Navigation shortforms
    "dashbrd":        "dashboard",
    "dashboad":       "dashboard",
    "prfile":         "profile",
    "setings":        "settings",
    "settngs":        "settings",

    # Telugu romanized shortforms
    "repu":           "tomorrow",
    "naadhu":         "tomorrow",
    "naaku":          "for me",
    "naku":           "for me",
    "ivvu":           "give",
    "kavali":         "need",
    "chupinchu":      "show",
    "weak ga":        "weak",
    "undhi":          "is",
    "undi":           "is",
    "cheyyi":         "do",
    "chadavali":      "study",
    "em":             "what",
    "ento":           "what",
    "ekkuva":         "more",
    "takkuva":        "less",

    # Hindi romanized
    "kal":            "tomorrow",
    "aaj":            "today",
    "kl":             "tomorrow",
    "kya":            "what",
    "karo":           "do",
    "chahiye":        "need",
    "padhna":         "study",
    "mujhe":          "for me",
    "dekho":          "show",

    # Tamil romanized
    "enna":           "what",
    "paaru":          "show",
    "pannu":          "do",
    "kodu":           "give",
    "padikanum":      "study",
}

# Short forms that carry intent meaning (not just spelling)
SHORT_FORMS = {
    "q&a":      "question and answer",
    "mcq":      "multiple choice question",
    "gk":       "general knowledge",
    "cs":       "computer science",
    "cse":      "computer science engineering",
    "os":       "operating systems",
    "cn":       "computer networks",
    "dbms":     "database management systems",
    "ai":       "artificial intelligence",
    "ml":       "machine learning",
    "ds":       "data structures",
    "algo":     "algorithms",
    "phy":      "physics",
    "chem":     "chemistry",
    "bio":      "biology",
    "geo":      "geography",
    "rrb":      "railway",
    "ibps":     "banking",
    "upsc":     "upsc",
    "appsc":    "appsc",
    "tspsc":    "tspsc",
    "ssc":      "ssc",
}


class SpellCorrector:
    def __init__(self):
        self.corrections = {k.lower(): v.lower() for k, v in CORRECTIONS.items()}
        self.short_forms = {k.lower(): v.lower() for k, v in SHORT_FORMS.items()}

    def correct(self, text: str) -> str:
        """
        Applies spell correction to the input text.
        Returns the corrected text (lowercase).
        """
        corrected = text.lower().strip()

        # 1. Apply multi-word corrections first (longest match first)
        sorted_corrections = sorted(self.corrections.keys(), key=len, reverse=True)
        for wrong in sorted_corrections:
            if wrong in corrected:
                corrected = corrected.replace(wrong, self.corrections[wrong])

        # 2. Expand short forms (word-boundary aware)
        for short, full in self.short_forms.items():
            corrected = re.sub(r'\b' + re.escape(short) + r'\b', full, corrected)

        # 3. Clean up extra whitespace
        corrected = " ".join(corrected.split())
        return corrected


# Singleton instance
_corrector_instance = None

def get_corrector() -> SpellCorrector:
    global _corrector_instance
    if _corrector_instance is None:
        _corrector_instance = SpellCorrector()
    return _corrector_instance


if __name__ == "__main__":
    # Quick test
    corrector = SpellCorrector()
    test_inputs = [
        "mak me a timtable plz",
        "i hav exm nxt wk",
        "giv me 100 qustions on maths",
        "repu exam undhi timetable ivvu",
        "shw my progres",
        "naaku {subject} weak ga undhi",
        "opn boks",
        "wanna stdy physics",
        "kal exam hai kuch nahi padha",
        "i hav physics exm tmrw",
    ]
    print("SpellCorrector Test:")
    for inp in test_inputs:
        out = corrector.correct(inp)
        print(f"  IN:  {inp}")
        print(f"  OUT: {out}\n")
