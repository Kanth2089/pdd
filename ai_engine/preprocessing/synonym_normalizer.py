"""
StudyTime AI — Synonym Normalizer (Level 0)
Maps student slang, abbreviations, and informal expressions
to canonical normalized forms for consistent NLP processing.
"""

import re

# ── SYNONYM MAPPINGS ──────────────────────────────────────────────────────────
# Format: { "input pattern": "canonical output" }

SUBJECT_SYNONYMS = {
    # Mathematics
    r"\bmaths?\b":              "mathematics",
    r"\bmathemaics\b":          "mathematics",
    r"\bm1\b|\bm2\b|\bm3\b":   "mathematics",
    r"\balgebra\b":             "mathematics",
    r"\bcalculus\b":            "mathematics",
    r"\btrigonometry\b":        "mathematics",
    r"\bgeometry\b":            "mathematics",
    r"\barithmetic\b":          "mathematics",
    # Physics
    r"\bphy\b":                 "physics",
    r"\bmechanics\b":           "physics",
    # Chemistry
    r"\bchem\b":                "chemistry",
    r"\borganic chem\b":        "organic chemistry",
    # Biology
    r"\bbio\b":                 "biology",
    r"\bbotany\b":              "biology",
    r"\bzoology\b":             "biology",
    # Computer Science
    r"\bcse?\b|\bcomp sci\b":   "computer science",
    r"\bprogramming\b|\bcoding\b": "computer science",
    r"\bdata structures\b|\bds\b": "data structures",
    r"\balgos?\b":              "algorithms",
    r"\bdbms?\b|\bdatabase\b":  "database management",
    r"\bcn\b|\bnetworking\b|\bcomputer networks\b": "computer networks",
    r"\boperating systems?\b|\bos\b": "operating systems",
    # AI/ML
    r"\bartificial intelligence\b|\bai\b": "artificial intelligence",
    r"\bmachine learning\b|\bml\b": "machine learning",
    # General
    r"\bgk\b|\bgeneral knowledge\b": "general knowledge",
    r"\bcurrent affairs\b":     "general knowledge",
    r"\bpolity\b|\bpolitics\b": "polity",
    r"\bgeo\b":                 "geography",
    r"\bhistory\b|\bindian history\b": "history",
    r"\beng\b|\benglish grammar\b": "english",
    r"\bquant\b|\bquantitative\b": "aptitude",
    r"\baptitude\b|\bapt\b":    "aptitude",
    r"\blogical reasoning\b|\breasoning\b": "reasoning",
}

EXAM_SYNONYMS = {
    r"\bpolice si\b|\bsi exam\b|\bsub inspector\b": "police si",
    r"\bpolice constable\b|\bpolice exam\b": "police exam",
    r"\bgroups?\b|\bappsc groups?\b|\btspsc groups?\b": "groups exam",
    r"\bbanking\b|\bbank po\b|\bibps\b|\bsbi\b|\bbank clerk\b": "banking exam",
    r"\brailway\b|\brrb\b|\bntpc\b|\brailway group d\b": "railway exam",
    r"\bupsc\b|\bias exam\b|\bcivil services\b": "upsc exam",
    r"\bssc cgl\b|\bssc chsl\b|\bssc\b": "ssc exam",
    r"\bappsc\b|\bandhra pradesh psc\b": "appsc exam",
    r"\btspsc\b|\btelangana psc\b": "tspsc exam",
    r"\bjee main\b|\bjee advanced\b|\biit jee\b|\bjee\b": "jee exam",
    r"\bneet\b|\bmedical entrance\b": "neet exam",
    r"\bsemester exam\b|\bmidterms?\b|\bfinals?\b|\binternal\b": "college exam",
    r"\bboard exam\b|\bcbse\b|\bstate board\b": "school exam",
}

ACTION_SYNONYMS = {
    # Create
    r"\b(make|build|generate|create|design|prepare|give me a)\s+timetable\b": "create timetable",
    r"\b(make|build|create|give|generate)\s+schedule\b": "create timetable",
    r"\bplan\s+(my\s+)?study\b": "create timetable",
    r"\bstudy plan\b": "create timetable",
    r"\btime table\b": "timetable",

    # View
    r"\b(show|display|see|view|check)\s+(my\s+)?(timetable|schedule)\b": "view timetable",

    # Weak subject
    r"\bweak (in|at|with)\b": "weak subject",
    r"\bstruggling with\b": "weak subject",
    r"\bcan't understand\b|\bcannot understand\b": "weak subject",
    r"\bbad at\b": "weak subject",

    # Progress
    r"\b(show|display|check)\s+(my\s+)?(progress|marks|score|performance)\b": "show progress",
    r"\bhow am i doing\b": "show progress",
    r"\bmy accuracy\b": "show progress",

    # Open actions
    r"\b(open|go to|navigate to|show|launch)\s+books?\b": "open books",
    r"\b(open|go to|navigate to|show)\s+dashboard\b": "open dashboard",
    r"\b(open|go to|navigate to|show)\s+profile\b": "open profile",
    r"\b(open|go to|navigate to|show)\s+settings?\b": "open settings",
    r"\b(open|go to|navigate to|show)\s+exams?\b": "open exams",
    r"\b(open|go to|navigate to|show)\s+progress\b": "open progress",
}

TELUGU_NORMALIZATIONS = {
    # Time expressions
    r"\brepu\b|\bnaadhu\b":     "tomorrow",
    r"\bee roju\b|\beei roju\b": "today",
    r"\bninna\b|\bninadhu\b":   "yesterday",
    r"\bee vaaram\b":           "this week",
    r"\bnext vaaram\b":         "next week",
    r"\bee nela\b":             "this month",

    # Verbs / Actions
    r"\bivvu\b|\bkavali\b|\bivvandi\b": "give",
    r"\bchupinchu\b|\bchupinchandi\b": "show",
    r"\bcheyyi\b|\bcheyyandi\b": "do",
    r"\bchadavali\b|\bchaduvukodamu\b": "study",
    r"\bcheppandi\b|\bchepu\b": "tell",
    r"\btiseyyi\b":             "remove",
    r"\bpettu\b|\bekkuva pettu\b": "allocate more",
    r"\bveyi\b":                "put",

    # Descriptors
    r"\bweak ga undhi\b|\bweak ga undi\b": "is weak",
    r"\bundhi\b|\bundi\b":      "is",
    r"\bchala kashtam\b":       "very difficult",
    r"\bchala\b":               "very",
    r"\bekkuva\b":              "more",
    r"\btakkuva\b":             "less",
    r"\bnaaku\b|\bnaku\b":      "",
    r"\bmanchi\b":              "good",
    r"\bbagundi\b|\bbagunnadi\b": "is good",
    r"\bartham\b":              "understand",
    r"\bartham kadu\b":         "don't understand",
    r"\bkaadu\b|\bkadu\b":      "no",
    r"\bana\b":                 "i",

    # Exam-specific
    r"\btimetable lo\b":        "in timetable",
    r"\bexam ki\b|\bexam ku\b": "for exam",
}

HINDI_NORMALIZATIONS = {
    r"\bkal\b":                 "tomorrow",
    r"\baaj\b":                 "today",
    r"\bkl\b":                  "tomorrow",
    r"\bparso\b":               "day after tomorrow",
    r"\bpichle hafte\b":        "last week",
    r"\bagle hafte\b":          "next week",
    r"\bmujhe\b|\bhamein\b":    "",
    r"\bchahiye\b|\bdena\b":    "give",
    r"\bdekhao\b|\bdikhaao\b":  "show",
    r"\bpadna\b|\bpadhna\b":    "study",
    r"\bkaro\b|\bkijiye\b":     "do",
    r"\bkamzor\b":              "weak",
    r"\bsamajh nahi aata\b":    "don't understand",
    r"\btaiyari\b|\btayari\b":  "preparation",
    r"\bbanao\b|\bbana do\b":   "create",
    r"\bdikhaao\b|\bdikhao\b":  "show",
}

TAMIL_NORMALIZATIONS = {
    r"\benna\b":                "what",
    r"\bpaaru\b|\bpaarunga\b":  "show",
    r"\bpannu\b|\bpannunga\b":  "do",
    r"\bkodu\b|\bkodunka\b":    "give",
    r"\bpadikanum\b|\bpadikkanum\b": "study",
    r"\bpuriyavillai\b":        "don't understand",
    r"\bna\b|\bnaan\b":         "i",
    r"\benakku\b|\benaakku\b":  "",
    r"\bvanakkam\b":            "hello",
    r"\bnandri\b":              "thank you",
    r"\bsollungo\b":            "tell",
}


class SynonymNormalizer:
    def __init__(self):
        # Compile all pattern groups
        self._patterns = []
        for pattern_dict in [
            TELUGU_NORMALIZATIONS,
            HINDI_NORMALIZATIONS,
            TAMIL_NORMALIZATIONS,
            SUBJECT_SYNONYMS,
            EXAM_SYNONYMS,
            ACTION_SYNONYMS,
        ]:
            for pattern, replacement in pattern_dict.items():
                self._patterns.append((re.compile(pattern, re.IGNORECASE), replacement))

    def normalize(self, text: str) -> str:
        """
        Applies all synonym mappings to produce a normalized English text.
        """
        normalized = text.lower().strip()
        for compiled_pattern, replacement in self._patterns:
            normalized = compiled_pattern.sub(replacement, normalized)

        # Clean up extra spaces
        normalized = re.sub(r'\s+', ' ', normalized).strip()
        return normalized


# Singleton instance
_normalizer_instance = None

def get_normalizer() -> SynonymNormalizer:
    global _normalizer_instance
    if _normalizer_instance is None:
        _normalizer_instance = SynonymNormalizer()
    return _normalizer_instance


if __name__ == "__main__":
    normalizer = SynonymNormalizer()
    test_inputs = [
        "naaku maths chala weak undhi timetable lo ekkuva time pettu",
        "repu exam undhi em chadavali",
        "kal exam hai timetable bana do",
        "mujhe banking ke questions chahiye",
        "give me gk questions for police si exam",
        "enakku physics puriyavillai help pannu",
        "I wanna make a study plan for maths",
    ]
    print("SynonymNormalizer Test:")
    for inp in test_inputs:
        out = normalizer.normalize(inp)
        print(f"  IN:  {inp}")
        print(f"  OUT: {out}\n")
