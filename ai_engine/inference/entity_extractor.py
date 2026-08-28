"""
StudyTime AI — Entity Extractor (Level 2)
Extracts subjects, exams, activities, numbers, dates,
time expressions, difficulty, goals, and durations from user input.
"""

import re
from datetime import datetime, timedelta
from typing import Dict, Optional


class EntityExtractor:
    def __init__(self):
        # ── SUBJECT MAP ──────────────────────────────────────────────────────
        self.subject_map = {
            "Mathematics": [
                "math", "maths", "mathematics", "mats", "matths", "m1", "m2", "m3",
                "algebra", "calculus", "geometry", "trigonometry", "arithmetic",
                "mensuration", "statistics", "probability", "number theory"
            ],
            "Physics": ["physics", "phy", "mechanics", "waves", "optics", "thermodynamics"],
            "Chemistry": ["chemistry", "chem", "organic chemistry", "inorganic", "physical chemistry"],
            "Biology": ["biology", "bio", "botany", "zoology", "genetics", "ecology", "physiology"],
            "Computer Science": ["cs", "cse", "computer science", "comp sci", "programming", "coding", "computer"],
            "Data Structures": ["data structures", "ds", "stack", "queue", "linked list", "tree", "graph"],
            "Algorithms": ["algorithms", "algo", "sorting", "searching", "dynamic programming"],
            "Operating Systems": ["os", "operating system", "operating systems", "process", "thread", "memory management"],
            "Database Management": ["dbms", "database", "databases", "database management", "sql", "normalization"],
            "Computer Networks": ["cn", "computer networks", "networking", "network", "tcp", "ip", "osi model"],
            "Artificial Intelligence": ["ai", "artificial intelligence", "machine learning", "ml", "deep learning", "neural network"],
            "English": ["english", "eng", "grammar", "comprehension", "vocabulary", "writing skills"],
            "History": ["history", "hist", "histroy", "indian history", "world history", "ancient history", "modern history"],
            "Geography": ["geography", "geo", "physical geography", "indian geography", "world geography"],
            "Polity": ["polity", "politics", "political science", "constitution", "governance"],
            "Economics": ["economics", "economy", "economic", "finance", "banking economics"],
            "General Knowledge": ["gk", "general knowledge", "current affairs", "general awareness"],
            "Aptitude": ["aptitude", "quant", "quantitative aptitude", "quantitative", "numerical ability"],
            "Reasoning": ["reasoning", "logical reasoning", "verbal reasoning", "non-verbal reasoning"],
            "Science": ["science", "general science", "physics chemistry biology", "pcb", "pcm"],
            "Social Studies": ["social", "social studies", "social science", "civics"],
            "Machine Learning": ["machine learning", "ml", "neural networks", "deep learning"],
        }

        # ── EXAM MAP ─────────────────────────────────────────────────────────
        self.exam_map = {
            "Police SI":  ["police si", "si exam", "sub inspector", "police constable", "police exam", "ap police", "ts police", "dsp"],
            "Groups":     ["groups", "group 1", "group 2", "group 4", "appsc groups", "tspsc groups"],
            "Banking":    ["banking", "bank", "ibps", "ibps po", "sbi po", "sbi", "bank clerk", "bank po", "rrb po"],
            "Railway":    ["railway", "rrb", "ntpc", "railway group d", "rrb ntpc", "rrb alp"],
            "UPSC":       ["upsc", "ias", "ips", "civil services", "ias exam", "civil services exam"],
            "SSC":        ["ssc", "ssc cgl", "ssc chsl", "ssc mts", "staff selection"],
            "APPSC":      ["appsc", "andhra pradesh psc", "andhra pradesh public service"],
            "TSPSC":      ["tspsc", "telangana psc", "telangana public service"],
            "JEE":        ["jee", "jee main", "jee advanced", "iit jee", "iit entrance"],
            "NEET":       ["neet", "medical entrance", "neet ug", "aiims"],
            "School":     ["school exam", "cbse", "state board", "10th", "class 10", "class 12", "12th", "board exam", "intermediate"],
            "College":    ["college exam", "semester", "internal exam", "mid term", "finals", "university exam", "b.tech", "btech"],
        }

        # ── ACTIVITY MAP ─────────────────────────────────────────────────────
        self.activity_map = {
            "study":        ["study", "read", "learn", "chadavalana"],
            "revision":     ["revision", "revise", "review", "recap"],
            "practice":     ["practice", "solve", "attempt"],
            "mock_test":    ["mock test", "mock exam", "full test", "simulate"],
            "mcq":          ["mcq", "multiple choice", "questions", "quiz"],
            "notes":        ["notes", "note taking", "make notes", "write notes"],
            "assignment":   ["assignment", "homework", "project", "submission"],
            "break":        ["break", "rest", "relax", "pause"],
            "sleep":        ["sleep", "rest", "nap"],
            "pomodoro":     ["pomodoro", "25 minute", "focus session"],
        }

        # Build inverted indices for fast lookup
        self.inv_subject_map = {}
        for canonical, syns in self.subject_map.items():
            for syn in syns:
                self.inv_subject_map[syn.lower()] = canonical

        self.inv_exam_map = {}
        for canonical, syns in self.exam_map.items():
            for syn in syns:
                self.inv_exam_map[syn.lower()] = canonical

        self.inv_activity_map = {}
        for canonical, syns in self.activity_map.items():
            for syn in syns:
                self.inv_activity_map[syn.lower()] = canonical

    def extract_entities(self, text: str) -> Dict:
        """
        Extracts all entities from the text.
        Returns a dict with any combination of:
        SUBJECT, EXAM, ACTIVITY, NUMBER, DIFFICULTY, TIME, DATE, DURATION, GOAL
        """
        entities = {}
        text_lower = text.lower()

        # 1. NUMBER (count / questions / marks)
        num_match = re.search(r'\b(\d+)\b', text_lower)
        if num_match:
            val = int(num_match.group(1))
            if 1 <= val <= 10000:
                entities["NUMBER"] = val

        # 2. DIFFICULTY
        if re.search(r'\b(hard|harder|difficult|tough|advanced)\b', text_lower):
            entities["DIFFICULTY"] = "Hard"
        elif re.search(r'\b(easy|easier|simple|basic|beginner)\b', text_lower):
            entities["DIFFICULTY"] = "Easy"
        elif re.search(r'\b(medium|moderate|normal|standard)\b', text_lower):
            entities["DIFFICULTY"] = "Medium"

        # 3. DURATION (e.g., "2 hours", "45 minutes", "1.5 hours")
        dur_match = re.search(
            r'(\d+(?:\.\d+)?)\s*(hour|hr|minute|min|mins?|hours?|hrs?)',
            text_lower
        )
        if dur_match:
            amount = float(dur_match.group(1))
            unit   = dur_match.group(2)
            if "hour" in unit or "hr" in unit:
                entities["DURATION"] = amount  # in hours
            else:
                entities["DURATION"] = round(amount / 60, 2)  # convert to hours

        # 4. TIME EXPRESSION
        time_expressions = {
            r"\btoday\b":         "Today",
            r"\btomorrow\b":      "Tomorrow",
            r"\byesterday\b":     "Yesterday",
            r"\bnext week\b":     "Next Week",
            r"\blast week\b":     "Last Week",
            r"\bnext month\b":    "Next Month",
            r"\bthis week\b":     "This Week",
            r"\bthis weekend\b":  "This Weekend",
            r"\btonight\b":       "Tonight",
            r"\bthis morning\b":  "This Morning",
            r"\bthis evening\b":  "This Evening",
            r"\bnext monday\b":   "Next Monday",
            r"\bnext tuesday\b":  "Next Tuesday",
            r"\bnext sunday\b":   "Next Sunday",
            r"\bin (\d+) days?\b": None,  # Dynamic
        }

        for pattern, value in time_expressions.items():
            if value is None:
                # Dynamic match
                m = re.search(pattern, text_lower)
                if m:
                    days = int(m.group(1))
                    future = datetime.now() + timedelta(days=days)
                    entities["TIME"] = future.strftime("%Y-%m-%d")
                    break
            else:
                if re.search(pattern, text_lower):
                    entities["TIME"] = value
                    break

        # 5. ABSOLUTE DATE (e.g., "August 25", "25 August", "25/08")
        date_patterns = [
            r'(\d{1,2})[/-](\d{1,2})(?:[/-](\d{2,4}))?',
            r'(january|february|march|april|may|june|july|august|september|october|november|december)\s+(\d{1,2})',
            r'(\d{1,2})\s+(january|february|march|april|may|june|july|august|september|october|november|december)',
        ]
        month_names = {
            "january": 1, "february": 2, "march": 3, "april": 4,
            "may": 5, "june": 6, "july": 7, "august": 8,
            "september": 9, "october": 10, "november": 11, "december": 12
        }
        if "DATE" not in entities:
            for pat in date_patterns:
                m = re.search(pat, text_lower)
                if m:
                    try:
                        groups = m.groups()
                        # Try to parse as date
                        if groups[0].isdigit():
                            day, month = int(groups[0]), int(groups[1]) if groups[1].isdigit() else month_names.get(groups[1], 1)
                        else:
                            month = month_names.get(groups[0], 1)
                            day   = int(groups[1])
                        year = datetime.now().year
                        date_str = f"{year}-{month:02d}-{day:02d}"
                        entities["DATE"] = date_str
                    except Exception:
                        pass
                    break

        # 6. TIME OF DAY
        time_of_day = re.search(
            r'\b(\d{1,2}(?::\d{2})?\s*(?:am|pm))\b|\b(morning|afternoon|evening|night)\b',
            text_lower
        )
        if time_of_day:
            entities["TIME_OF_DAY"] = time_of_day.group(0).strip()

        # 7. SUBJECT (longest match first)
        sorted_syns = sorted(self.inv_subject_map.keys(), key=len, reverse=True)
        for syn in sorted_syns:
            if re.search(r'\b' + re.escape(syn) + r'\b', text_lower):
                entities["SUBJECT"] = self.inv_subject_map[syn]
                break

        # 8. EXAM (longest match first)
        sorted_exams = sorted(self.inv_exam_map.keys(), key=len, reverse=True)
        for syn in sorted_exams:
            if re.search(r'\b' + re.escape(syn) + r'\b', text_lower):
                entities["EXAM"] = self.inv_exam_map[syn]
                break

        # 9. ACTIVITY
        sorted_acts = sorted(self.inv_activity_map.keys(), key=len, reverse=True)
        for syn in sorted_acts:
            if re.search(r'\b' + re.escape(syn) + r'\b', text_lower):
                entities["ACTIVITY"] = self.inv_activity_map[syn]
                break

        # 10. GOAL (score target)
        goal_match = re.search(r'score\s*(\d+)\s*%|(\d+)\s*%\s*(score|marks|target)', text_lower)
        if goal_match:
            score = goal_match.group(1) or goal_match.group(2)
            if score:
                entities["GOAL"] = f"Score {score}%"

        # 11. LANGUAGE
        if re.search(r'\b(telugu)\b', text_lower):
            entities["LANGUAGE"] = "Telugu"
        elif re.search(r'\b(hindi)\b', text_lower):
            entities["LANGUAGE"] = "Hindi"
        elif re.search(r'\b(tamil)\b', text_lower):
            entities["LANGUAGE"] = "Tamil"
        elif re.search(r'\b(english)\b', text_lower) and "LANGUAGE" not in entities:
            entities["LANGUAGE"] = "English"

        return entities
