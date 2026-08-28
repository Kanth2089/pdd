"""
StudyTime AI — Exam Engine (Level 4, 5)
Exam-specific intelligence: preparation roadmaps, 
priority matrices, syllabus mapping, and days-remaining calculation.
"""

from datetime import datetime, timedelta
from typing import Optional, Dict, List


# ── EXAM KNOWLEDGE BASE ───────────────────────────────────────────────────────
EXAM_PROFILES = {
    "police_si": {
        "full_name":    "Police SI (Sub-Inspector) Exam",
        "phases":       ["Written Test", "Physical Test", "Medical", "Interview"],
        "subjects":     ["General Knowledge", "Reasoning", "Aptitude", "English", "Current Affairs"],
        "key_topics": {
            "General Knowledge":  ["Indian History", "Indian Polity", "Geography", "Science", "AP/TS State GK"],
            "Reasoning":          ["Logical Reasoning", "Analogy", "Coding-Decoding", "Series"],
            "Aptitude":           ["Number System", "Percentage", "Profit & Loss", "Time & Work", "Speed"],
            "English":            ["Grammar", "Comprehension", "Vocabulary", "Sentence Correction"],
            "Current Affairs":    ["National Events", "International Events", "Awards", "Sports"],
        },
        "prep_months":  3,
        "daily_hours":  4,
        "exam_board":   "SLPRB (AP/TS)",
        "tips": [
            "Focus on AP/Telangana State GK as it carries high weightage",
            "Practice physical fitness daily — PET is eliminatory",
            "Solve at least 50 reasoning questions daily",
            "Read one newspaper daily for current affairs",
        ]
    },
    "groups": {
        "full_name":    "APPSC/TSPSC Groups Exam",
        "phases":       ["Prelims", "Mains", "Interview"],
        "subjects":     ["General Studies", "History", "Polity", "Geography", "Economics", "Science", "Current Affairs"],
        "key_topics": {
            "History":     ["Ancient India", "Medieval India", "Modern India", "AP/TS History"],
            "Polity":      ["Constitution", "Parliament", "State Government", "Local Bodies"],
            "Geography":   ["Physical Geography", "Indian Geography", "AP/TS Geography"],
            "Economics":   ["Indian Economy", "Budget", "Banking", "Agriculture"],
            "Science":     ["Physics", "Chemistry", "Biology", "Environment"],
            "Current Affairs": ["Daily News", "Government Schemes", "AP/TS News"],
        },
        "prep_months":  6,
        "daily_hours":  6,
        "exam_board":   "APPSC / TSPSC",
        "tips": [
            "NCERT books form the foundation — read them thoroughly",
            "AP/TS-specific content is crucial for state-level exams",
            "Practice previous 10 years papers",
            "Make short notes for quick revision",
        ]
    },
    "banking": {
        "full_name":    "IBPS/SBI Banking Exam",
        "phases":       ["Prelims", "Mains", "Interview (for PO)"],
        "subjects":     ["Quantitative Aptitude", "Reasoning", "English", "General Awareness", "Computer"],
        "key_topics": {
            "Quantitative Aptitude": ["Number Series", "Data Interpretation", "Percentage", "Profit-Loss", "Time-Work"],
            "Reasoning":    ["Puzzles", "Seating Arrangement", "Syllogism", "Inequality", "Input-Output"],
            "English":      ["Reading Comprehension", "Cloze Test", "Error Spotting", "Para-jumbles"],
            "General Awareness": ["Banking Awareness", "Current Affairs", "Economy", "Financial Terms"],
            "Computer":     ["Basics", "MS Office", "Internet", "Networking"],
        },
        "prep_months":  3,
        "daily_hours":  5,
        "exam_board":   "IBPS / SBI",
        "tips": [
            "DI (Data Interpretation) is the most important topic — practice daily",
            "Learn shortcut tricks for quant to save time",
            "Banking awareness — read RBI notifications and financial news",
            "Attempt daily mock tests to improve speed and accuracy",
        ]
    },
    "railway": {
        "full_name":    "RRB (Railway Recruitment Board) Exam",
        "phases":       ["CBT 1", "CBT 2", "Skill Test/Medical"],
        "subjects":     ["Mathematics", "General Intelligence & Reasoning", "General Science", "General Awareness"],
        "key_topics": {
            "Mathematics":  ["Number System", "LCM/HCF", "Percentage", "Profit-Loss", "Mensuration"],
            "Reasoning":    ["Analogy", "Classification", "Series", "Coding", "Venn Diagrams"],
            "General Science": ["Physics", "Chemistry", "Biology", "Everyday Science"],
            "General Awareness": ["History", "Geography", "Polity", "Current Affairs", "Railways GK"],
        },
        "prep_months":  3,
        "daily_hours":  4,
        "exam_board":   "RRB",
        "tips": [
            "CBT 1 is qualifying — focus on accuracy not just speed",
            "General Science gets more weightage in railway exams",
            "Practice previous RRB papers and analyze your mistakes",
            "Railway GK (railway terminology, zones, history) is unique to this exam",
        ]
    },
    "upsc": {
        "full_name":    "UPSC Civil Services Exam (IAS/IPS/IFS)",
        "phases":       ["Prelims", "Mains", "Interview (Personality Test)"],
        "subjects":     ["GS Paper I", "GS Paper II (CSAT)", "Optional Subject", "Essay"],
        "key_topics": {
            "GS I":        ["History", "Geography", "Indian Society", "Art & Culture"],
            "GS II":       ["Polity", "Governance", "IR", "Social Justice"],
            "GS III":      ["Economy", "Environment", "Science & Tech", "Disaster Management"],
            "GS IV":       ["Ethics", "Integrity", "Aptitude"],
            "CSAT":        ["Reading Comprehension", "Logical Reasoning", "Basic Numeracy"],
        },
        "prep_months":  12,
        "daily_hours":  8,
        "exam_board":   "UPSC",
        "tips": [
            "Start with NCERT books class 6-12 for all subjects",
            "Read The Hindu newspaper daily — make notes",
            "Answer writing practice is crucial for Mains",
            "Join a test series for Prelims mock tests",
        ]
    },
    "ssc": {
        "full_name":    "SSC CGL/CHSL Exam",
        "phases":       ["Tier I (CBE)", "Tier II (CBE)", "Tier III (Descriptive)", "Tier IV (Skill Test)"],
        "subjects":     ["Mathematics", "English", "Reasoning", "General Awareness"],
        "key_topics": {
            "Mathematics":  ["Algebra", "Geometry", "Trigonometry", "Mensuration", "Data Interpretation"],
            "English":      ["Vocabulary", "Grammar", "Reading Comprehension", "Idioms"],
            "Reasoning":    ["Analogy", "Matrix", "Series", "Coding", "Directions"],
            "General Awareness": ["History", "Geography", "Science", "Polity", "Current Affairs"],
        },
        "prep_months":  3,
        "daily_hours":  4,
        "exam_board":   "Staff Selection Commission",
        "tips": [
            "SSC Math has advanced geometry and trigonometry — master them",
            "English vocabulary and grammar are crucial for Tier II",
            "Practice SSC previous year papers — many questions repeat",
            "Time management is key — practice under timed conditions",
        ]
    },
    "jee": {
        "full_name":    "JEE Main / JEE Advanced (IIT Entrance)",
        "phases":       ["JEE Main", "JEE Advanced (for IIT)"],
        "subjects":     ["Mathematics", "Physics", "Chemistry"],
        "key_topics": {
            "Mathematics":  ["Calculus", "Algebra", "Coordinate Geometry", "Trigonometry", "Probability"],
            "Physics":      ["Mechanics", "Waves", "Optics", "Electricity", "Modern Physics"],
            "Chemistry":    ["Organic Chemistry", "Physical Chemistry", "Inorganic Chemistry"],
        },
        "prep_months":  12,
        "daily_hours":  8,
        "exam_board":   "NTA",
        "tips": [
            "NCERT is the bible for Chemistry — master it first",
            "Practice calculus and algebra daily for Math",
            "Solve JEE previous year papers from 2010 onwards",
            "Focus on concept clarity before attempting advanced problems",
        ]
    },
    "neet": {
        "full_name":    "NEET (Medical Entrance Exam)",
        "phases":       ["Single Exam"],
        "subjects":     ["Biology", "Chemistry", "Physics"],
        "key_topics": {
            "Biology":  ["Human Physiology", "Plant Physiology", "Genetics", "Evolution", "Ecology"],
            "Chemistry": ["Organic Chemistry", "Physical Chemistry", "Coordination Compounds"],
            "Physics":  ["Mechanics", "Thermodynamics", "Optics", "Modern Physics"],
        },
        "prep_months":  12,
        "daily_hours":  7,
        "exam_board":   "NTA",
        "tips": [
            "Biology carries 90 marks — it's the most important subject for NEET",
            "NCERT Biology must be read word-by-word",
            "Practice NEET previous year questions daily",
            "HC Verma for Physics concepts, NCERT + MS Chauhan for Chemistry",
        ]
    },
    "appsc": {
        "full_name":    "APPSC Exam",
        "subjects":     ["General Studies", "Telugu", "English", "Reasoning", "Aptitude"],
        "prep_months":  4,
        "daily_hours":  5,
        "exam_board":   "APPSC",
        "tips": ["Strong focus on Andhra Pradesh specific GK", "Telugu language is tested in most papers"]
    },
    "tspsc": {
        "full_name":    "TSPSC Exam",
        "subjects":     ["General Studies", "Telugu", "English", "Reasoning", "Aptitude"],
        "prep_months":  4,
        "daily_hours":  5,
        "exam_board":   "TSPSC",
        "tips": ["Strong focus on Telangana specific GK", "Telugu language is tested in most papers"]
    },
}

# Key words to map user input to exam profiles
EXAM_KEYWORD_MAP = {
    "police":   "police_si",
    "si ":      "police_si",
    "sub inspector": "police_si",
    "group":    "groups",
    "groups":   "groups",
    "appsc":    "appsc",
    "tspsc":    "tspsc",
    "bank":     "banking",
    "ibps":     "banking",
    "sbi":      "banking",
    "railway":  "railway",
    "rrb":      "railway",
    "upsc":     "upsc",
    "ias":      "upsc",
    "ssc":      "ssc",
    "jee":      "jee",
    "iit":      "jee",
    "neet":     "neet",
    "medical":  "neet",
}


class ExamEngine:
    """
    Provides exam-specific intelligence and preparation guidance.
    """

    def get_exam_profile(self, exam_input: str) -> Optional[Dict]:
        """Find the best matching exam profile."""
        exam_lower = exam_input.lower()
        for keyword, exam_key in EXAM_KEYWORD_MAP.items():
            if keyword in exam_lower:
                return EXAM_PROFILES.get(exam_key)
        return None

    def get_exam_key(self, exam_input: str) -> str:
        """Get the canonical exam key."""
        exam_lower = exam_input.lower()
        for keyword, exam_key in EXAM_KEYWORD_MAP.items():
            if keyword in exam_lower:
                return exam_key
        return "default"

    def calculate_preparation_plan(
        self,
        exam_name: str,
        exam_date: Optional[datetime],
        available_hours_per_day: float = 4,
        weak_subjects: list = None
    ) -> Dict:
        """Generate a preparation roadmap."""
        profile = self.get_exam_profile(exam_name)
        if not profile:
            profile = {"subjects": ["General Knowledge", "Reasoning", "English", "Aptitude"],
                       "tips": ["Study consistently every day", "Practice previous year papers"]}

        # Calculate time available
        days_left = None
        if exam_date:
            days_left = (exam_date - datetime.now()).days

        subjects = list(profile.get("subjects", []))

        # Boost weak subjects
        if weak_subjects:
            for sub in reversed(weak_subjects):
                if sub in subjects:
                    subjects.remove(sub)
                subjects.insert(0, sub)

        # Generate phase-based plan
        phases = self._generate_phases(subjects, days_left, available_hours_per_day)

        tips = profile.get("tips", [])

        # Build response
        response = self._build_response(exam_name, profile, days_left, phases, tips)

        return {
            "type":     "exam_plan",
            "intent":   "exam_preparation",
            "response": response,
            "data": {
                "exam_name":    exam_name,
                "days_left":    days_left,
                "subjects":     subjects,
                "phases":       phases,
                "tips":         tips,
            },
            "action": {
                "type":   "create_timetable",
                "screen": "timetable"
            }
        }

    def _generate_phases(
        self, subjects: list, days_left: Optional[int], daily_hours: float
    ) -> list:
        """Split preparation into phases based on available time."""
        phases = []
        if days_left is None:
            days_left = 90

        if days_left <= 3:
            phases.append({
                "phase": 1, "name": "Emergency Revision",
                "duration": f"{days_left} days",
                "focus": "Key topics only — formulas, key facts, quick revision",
                "daily_hours": daily_hours
            })
        elif days_left <= 14:
            phases.append({
                "phase": 1, "name": "Intensive Revision",
                "duration": f"{min(7, days_left)} days",
                "focus": "Complete revision of all subjects",
                "daily_hours": daily_hours
            })
            if days_left > 7:
                phases.append({
                    "phase": 2, "name": "Mock Tests",
                    "duration": f"{days_left - 7} days",
                    "focus": "Full mock tests + weak area improvement",
                    "daily_hours": daily_hours
                })
        elif days_left <= 30:
            third = days_left // 3
            phases.extend([
                {"phase": 1, "name": "Subject Coverage",
                 "duration": f"{third} days", "focus": f"Cover {subjects[:2]}", "daily_hours": daily_hours},
                {"phase": 2, "name": "Practice & Revision",
                 "duration": f"{third} days", "focus": "Practice questions + mock tests", "daily_hours": daily_hours},
                {"phase": 3, "name": "Final Revision",
                 "duration": f"{days_left - 2*third} days", "focus": "Quick revision + exam strategy", "daily_hours": daily_hours},
            ])
        else:
            quarter = days_left // 4
            phases.extend([
                {"phase": 1, "name": "Foundation",
                 "duration": f"{quarter} days", "focus": "NCERT / basics + all subjects overview", "daily_hours": daily_hours},
                {"phase": 2, "name": "In-depth Study",
                 "duration": f"{quarter} days", "focus": "Topic-wise deep study", "daily_hours": daily_hours},
                {"phase": 3, "name": "Practice",
                 "duration": f"{quarter} days", "focus": "Mock tests + practice papers", "daily_hours": daily_hours},
                {"phase": 4, "name": "Revision",
                 "duration": f"{days_left - 3*quarter} days", "focus": "Full revision + weak topics", "daily_hours": daily_hours},
            ])

        return phases

    def _build_response(self, exam_name, profile, days_left, phases, tips) -> str:
        full_name = profile.get("full_name", exam_name)
        parts = [f"📋 **{full_name} Preparation Plan**\n"]

        if days_left is not None:
            if days_left < 0:
                parts.append("⚠️ The exam has already passed.")
            else:
                parts.append(f"📅 **{days_left} days remaining** for the exam.\n")

        parts.append(f"🎯 **Key Subjects:** {', '.join(profile.get('subjects', [])[:5])}\n")

        if phases:
            parts.append("📌 **Study Phases:**")
            for p in phases:
                parts.append(f"  Phase {p['phase']}: {p['name']} ({p['duration']}) — {p['focus']}")

        if tips:
            parts.append("\n💡 **Expert Tips:**")
            for i, tip in enumerate(tips[:3], 1):
                parts.append(f"  {i}. {tip}")

        parts.append("\n✅ Want me to generate the full day-by-day timetable for this exam?")
        return "\n".join(parts)

    def get_days_remaining(self, exam_date: datetime) -> int:
        """Returns days remaining until exam_date."""
        return max(0, (exam_date - datetime.now()).days)
