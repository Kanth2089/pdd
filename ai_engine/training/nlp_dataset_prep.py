"""
StudyTime AI — NLP Dataset Preparation
Level 0-1: Generates 22,000+ training examples for intent classification.

Covers all 70+ intents including:
- Timetable management (create, view, modify, delete)
- Study planning (daily, weekly, monthly)
- All competitive exams (UPSC, SSC, APPSC, TSPSC, JEE, NEET, Police SI, Groups, Banking, Railway)
- Subject management
- MCQ / practice questions
- Progress & analytics
- Navigation / app control
- Motivation & productivity
- Multilingual: English, Telugu-English, Hindi-English, Tamil-English
- Typos, slang, Indian student language patterns
"""

import os
import random
import csv
import json

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_DIR = os.path.join(BASE_DIR, "dataset")

# ─── FULL INTENT TAXONOMY (70+ intents) ──────────────────────────────────────
INTENT_TEMPLATES = {

    # ── GENERAL ──
    "greeting": [
        "hello", "hi", "hey", "good morning", "good evening", "good afternoon",
        "good night", "namaste", "hi bro", "hello bot", "hey there", "what's up",
        "howdy", "hii", "heyy", "hlo", "hai", "namaskar", "yo", "greetings",
        "helo there", "hii bot", "hello hello", "sup", "hey ai", "hello studytime",
        "vanakkam", "namasthe", "slm", "salaam"
    ],
    "goodbye": [
        "bye", "goodbye", "see you", "catch you later", "exit", "quit", "stop",
        "cya", "tata", "see u", "later", "ok bye", "bye bye", "ok thanks bye",
        "signing off", "enough for now", "that's all", "ok exit", "close",
        "finish", "done for today", "alvida", "bbye", "ttyl"
    ],
    "thanks": [
        "thanks", "thank you", "thanks a lot", "thank u", "tq", "thx",
        "appreciate it", "dhanyavadalu", "shukriya", "nandri", "thank you so much",
        "thanks bro", "many thanks", "tysm", "ty", "thank u very much",
        "thanks a ton", "really helpful", "great help thank you"
    ],
    "help": [
        "help", "i need help", "help me", "what can you do", "can you help me",
        "how to use this app", "what features do you have", "i am confused",
        "guide me", "i don't know how to use this", "how does this work",
        "show me how", "what should i ask you", "tell me what you can do"
    ],
    "capabilities": [
        "what can you do?", "what are your features?", "tell me about yourself",
        "what do you do", "how can you help me study?", "what can i ask you",
        "what is your purpose", "what are your abilities", "what all can you do",
        "what topics can you help with", "how smart are you", "are you an ai"
    ],
    "out_of_domain": [
        "what is the weather today", "who is the prime minister",
        "tell me a joke", "what is cricket score", "play music for me",
        "who invented electricity", "what is the stock price",
        "predict lottery numbers", "write a love letter", "make me a movie"
    ],

    # ── TIMETABLE ──
    "create_timetable": [
        "make a timetable for {subject}", "create timetable for {subject}",
        "{subject} timetable ivvu", "naku {subject} timetable kavali",
        "make timetable for {time}", "give me a study schedule for {subject}",
        "plan my study for {subject}", "generate timetable for {subject}",
        "create {subject} schedule", "give me {time} timetable for {subject}",
        "timetable banao {subject}", "schedule bana do", "mujhe timetable chahiye",
        "make study plan", "create study schedule", "i want a study plan",
        "build timetable for me", "generate my schedule", "make timetable please",
        "naku schedule kavali", "repu ki timetable ivvu", "oka manci timetable ivvu",
        "nenu {subject} chadavalante timetable cheyyi", "make timetable for {exam}",
        "create {exam} preparation timetable", "7 day timetable for {exam}",
        "give me weekly timetable", "monthly study plan please",
        "design a study plan for me", "help me create a timetable",
        "i need a timetable", "can you make me a timetable",
        "plz make timtable", "mak timetablle", "creat timetable",
        "timtable bana", "timetable ivvandi", "timetable cheyandi"
    ],
    "view_timetable": [
        "show my timetable", "what is my schedule", "show timetable",
        "display timetable", "what is my study plan today", "timetable chupinchu",
        "let me see my timetable", "show today schedule", "view timetable",
        "see my schedule", "open timetable", "display schedule",
        "what am i studying today", "show my study plan",
        "timetable chupinchu bro", "timetable enti", "naaku timetable chupinchu",
        "shw my timetable", "view my schedule", "what is my plan",
        "show {time} timetable", "what's my plan for {time}",
        "check my schedule", "see today plan"
    ],
    "update_timetable": [
        "modify timetable", "change my schedule", "update timetable", "edit timetable",
        "change {subject} time", "move {subject} to {time}", "reschedule {subject}",
        "update my study plan", "change tomorrow schedule", "adjust timetable",
        "shift {subject} session", "modify my plan", "change schedule",
        "timetable update cheyyi", "schedule adjust cheyyi", "change timing",
        "i want to change my timetable", "can you update my schedule"
    ],
    "delete_timetable": [
        "delete timetable", "clear my schedule", "remove timetable",
        "cancel study plan", "reset schedule", "clear all sessions",
        "delete my schedule", "remove all study plans", "wipe timetable",
        "timetable delete cheyyi", "schedule cancel cheyyi", "clear timetable"
    ],
    "daily_schedule": [
        "show today's schedule", "what should i study today",
        "today's timetable", "today plan", "today ki timetable chupinchu",
        "what is today's plan", "aaj kya padhna hai", "ee roju timetable",
        "show me today's plan", "daily schedule show cheyyi"
    ],
    "weekly_schedule": [
        "show weekly schedule", "this week's plan", "weekly timetable",
        "7 day schedule", "plan for this week", "week ka plan",
        "show week plan", "ee vaaram timetable chupinchu"
    ],
    "monthly_schedule": [
        "monthly schedule", "month plan", "plan for this month",
        "30 day study plan", "create monthly timetable", "ee nela plan",
        "monthly timetable create cheyyi"
    ],

    # ── STUDY SESSION / TIMER ──
    "start_timer": [
        "start timer", "start study timer", "begin timer", "launch timer",
        "start countdown", "set timer", "start 25 minute timer",
        "start pomodoro", "start focus timer", "begin study session",
        "start {num} minute timer", "timer start cheyyi", "timer start karo"
    ],
    "stop_timer": [
        "stop timer", "end timer", "pause timer", "cancel timer",
        "stop countdown", "end session", "stop study session",
        "timer stop cheyyi", "timer band karo", "pause study"
    ],
    "resume_timer": [
        "resume timer", "continue timer", "unpause timer", "restart timer",
        "continue session", "resume study", "timer resume cheyyi"
    ],
    "focus_mode": [
        "start focus mode", "enable focus mode", "enter focus mode",
        "distraction free mode", "start deep work", "focus cheyyi",
        "focus mode start karo", "focus session start cheyyi"
    ],
    "pomodoro": [
        "start pomodoro", "pomodoro technique", "pomodoro session",
        "25 minute study", "25-5 timer", "focus break cycles",
        "pomodoro start cheyyi", "pomodoro explain cheyyi"
    ],
    "study_session": [
        "log study session", "i just studied {subject}", "record my study",
        "i studied {subject} for {num} hours", "add study session",
        "mark session complete", "i completed {subject} study",
        "nenu {subject} chadivanu", "study session record cheyyi"
    ],
    "study_hours": [
        "how many hours did i study", "show my study hours",
        "total study time", "weekly study hours", "daily study hours",
        "how much did i study today", "study time analytics",
        "nenu entha time chadivanu", "study hours chupinchu"
    ],

    # ── STUDY PLAN / RECOMMENDATIONS ──
    "study_plan": [
        "give me a study plan", "how should i prepare for {exam}",
        "study plan for {exam}", "i have {exam} next week",
        "revision plan for {subject}", "give me revision plan",
        "what should i study first", "prioritize my subjects",
        "make a 30 day plan", "create exam prep plan",
        "how to study for {exam}", "study plan cheyyi",
        "preparation plan for {exam}", "help me plan for {exam}",
        "naku study plan ivvu", "study plan banao"
    ],
    "what_to_study": [
        "what should i study today?", "what should i study tomorrow?",
        "what to study now", "suggest a subject to study",
        "i am bored what to study", "what next", "which subject next",
        "recommend me something to study", "ee roju em chadavali",
        "aaj kya padhun", "enna padikanum today", "suggest study topic",
        "what topic should i start with", "where to begin",
        "which subject should i focus on", "what to do next"
    ],
    "revision_plan": [
        "create revision plan", "revision schedule", "revise {subject}",
        "help me revise {subject}", "revision timetable", "revision cheyyi",
        "i need to revise everything", "full syllabus revision",
        "quick revision plan", "last minute revision"
    ],
    "break_time": [
        "i need a break", "when should i take a break", "break time",
        "how long should i rest", "take a rest", "break le lo",
        "break kavali", "i am tired", "suggest break schedule"
    ],
    "sleep": [
        "how many hours should i sleep", "sleep schedule", "when to sleep",
        "sleep during exam time", "sleep advice", "sleep tips for students",
        "ratri entha time padukovali", "nidra ela undali"
    ],

    # ── SUBJECTS ──
    "mathematics": [
        "help me with maths", "i have maths exam", "maths is hard",
        "maths questions please", "mathematics study plan",
        "maths weak undhi", "maths lo help cheyyi", "maths ke questions do",
        "algebra help", "calculus study", "trigonometry practice"
    ],
    "physics": [
        "physics questions", "help with physics", "physics weak undhi",
        "physics exam preparation", "physics ke questions do",
        "mechanics help", "i don't understand physics"
    ],
    "chemistry": [
        "chemistry questions", "organic chemistry help", "chemistry weak",
        "chemistry exam prep", "inorganic chemistry study plan"
    ],
    "biology": [
        "biology questions", "biology study plan", "bio weak undhi",
        "biology exam preparation", "help me with biology",
        "neet biology questions"
    ],
    "computer_science": [
        "computer science questions", "programming help", "coding questions",
        "data structures help", "algorithms practice", "dbms questions",
        "operating systems study", "networking questions"
    ],
    "general_knowledge": [
        "gk questions", "general knowledge questions", "current affairs",
        "gk for police exam", "gk for banking", "daily gk",
        "give me gk questions", "current affairs questions"
    ],
    "subject": [
        "add subject {subject}", "remove subject {subject}", "list my subjects",
        "what subjects do i have", "show my courses", "my subjects",
        "subjects chupinchu", "subjects list show cheyyi"
    ],
    "topic": [
        "what topics are left", "pending topics", "completed topics",
        "topics for {subject}", "mark topic complete", "which topic next",
        "topic list chupinchu"
    ],
    "weak_subject": [
        "i am weak in {subject}", "my {subject} is weak", "my {subject} is bad",
        "i need to improve {subject}", "i don't understand {subject}",
        "{subject} is very hard for me", "i am struggling with {subject}",
        "{subject} weak ga undhi", "i fail in {subject}",
        "naku {subject} artham kadu", "{subject} chala kashtamga undhi",
        "maths mein weak hoon", "mujhe {subject} samajh nahi aata",
        "enakku {subject} puriyavillai", "{subject} lo marks takkuva vasthunnai"
    ],
    "strong_subject": [
        "my {subject} is strong", "i am good at {subject}",
        "{subject} bagundi", "{subject} mein achha hoon",
        "i like {subject}", "{subject} is my strength"
    ],

    # ── EXAMS ──
    "exam_preparation": [
        "how to prepare for {exam}", "exam preparation tips",
        "i am preparing for {exam}", "help me with {exam} preparation",
        "exam ki preparation ela cheyyali", "exam prep strategy",
        "{exam} ki tayari kaise karein", "{exam} preparation plan",
        "help me crack {exam}", "{exam} crack karana hai",
        "what to study for {exam}", "{exam} syllabus"
    ],
    "exam_schedule": [
        "when is my exam", "my exam date", "exam schedule",
        "naaku exam ennaadu", "exam kb hai", "exam date chupinchu",
        "upcoming exams", "set exam date", "add exam date",
        "my exam is on {date}"
    ],
    "exam_date": [
        "my exam is on {date}", "exam on {date}", "exam date is {date}",
        "add exam date {date}", "exam {date} undhi", "exam kb hai {date}",
        "i have exam {time}", "exam is {time}"
    ],
    "competitive_exam": [
        "competitive exam preparation", "how to crack competitive exams",
        "competitive exam study plan", "govt exam preparation",
        "i want to crack competitive exam", "government exam"
    ],
    "police_exam": [
        "police exam preparation", "police si exam", "si exam study plan",
        "prepare for police si", "police constable exam", "dsp exam",
        "police exam questions", "si exam questions", "ap police exam",
        "ts police exam", "police exam syllabus", "police si preparation"
    ],
    "si_exam": [
        "si exam", "sub inspector exam", "sub inspector preparation",
        "si exam syllabus", "si exam questions", "si exam tips"
    ],
    "groups_exam": [
        "groups exam", "group 1 exam", "group 2 exam", "group 4 exam",
        "appsc groups", "tspsc groups", "groups preparation",
        "groups exam questions", "groups syllabus"
    ],
    "banking_exam": [
        "banking exam preparation", "ibps exam", "sbi po exam",
        "bank clerk exam", "bank po preparation", "banking syllabus",
        "banking questions", "ibps po questions", "bank exam study plan",
        "how to crack banking exam", "banking exam tips"
    ],
    "railway_exam": [
        "railway exam preparation", "rrb exam", "ntpc exam",
        "railway group d", "rrb questions", "railway syllabus",
        "railway job preparation", "rrb ntpc study plan"
    ],
    "upsc_exam": [
        "upsc preparation", "ias exam", "upsc syllabus",
        "upsc study plan", "how to crack upsc", "civil services exam",
        "upsc questions", "upsc tips", "ias preparation"
    ],
    "ssc_exam": [
        "ssc preparation", "ssc cgl exam", "ssc chsl",
        "ssc questions", "ssc study plan", "ssc syllabus",
        "how to crack ssc", "ssc cgl tips"
    ],
    "appsc_exam": [
        "appsc preparation", "appsc exam", "appsc groups",
        "appsc syllabus", "andhra pradesh psc exam", "appsc questions",
        "appsc ae exam", "appsc study plan"
    ],
    "tspsc_exam": [
        "tspsc preparation", "tspsc exam", "tspsc groups",
        "tspsc syllabus", "telangana psc exam", "tspsc questions",
        "tspsc study plan", "ts groups exam"
    ],
    "jee": [
        "jee preparation", "jee main preparation", "jee advanced",
        "iit jee preparation", "how to crack jee", "jee study plan",
        "jee maths questions", "jee physics help", "jee syllabus"
    ],
    "neet": [
        "neet preparation", "neet study plan", "how to crack neet",
        "neet biology questions", "neet chemistry help", "neet physics",
        "neet syllabus", "medical entrance exam prep"
    ],
    "school_study": [
        "school exam preparation", "cbse exam", "state board exam",
        "class 10 preparation", "class 12 preparation", "board exam",
        "school study plan", "help me with school exams",
        "10th class preparation", "intermediate preparation"
    ],
    "college_study": [
        "college exam preparation", "semester exam", "internal exam",
        "college study plan", "university exam", "mid term exam",
        "semester preparation", "college mid term", "final exam"
    ],

    # ── PRACTICE / MCQ ──
    "generate_questions": [
        "give me {num} questions on {subject}", "generate {subject} mcqs",
        "{subject} questions ivvu", "give {num} {subject} questions",
        "practice questions for {subject}", "{subject} mcqs ivvu",
        "naku {subject} questions kavali", "give me some questions on {subject}",
        "i want to practice {subject}", "generate {num} mcqs for {subject}",
        "mock test for {subject}", "start quiz on {subject}",
        "give {subject} questions", "questions cheyyi {subject}",
        "100 questions for {exam}", "give {num} {exam} questions",
        "give me 100 police si questions", "banking mcqs please",
        "railway general knowledge questions", "upsc previous questions",
        "ssc aptitude questions", "give reasoning questions",
        "give aptitude questions", "give me current affairs questions",
        "generate {num} easy questions", "generate {num} hard questions",
        "medium difficulty questions please"
    ],
    "practice_questions": [
        "i want to practice", "give me practice questions", "practice karna hai",
        "practice questions please", "practice set please"
    ],
    "mock_test": [
        "start mock test", "give me mock test", "mock test please",
        "simulate exam", "full length mock test", "mock exam start karo",
        "mock test start cheyyi", "mock test for {exam}", "practice exam"
    ],
    "generate_more_questions": [
        "give me more", "generate more", "i need more questions",
        "next batch", "more mcqs", "give me {num} more",
        "more questions please", "generate next batch", "next set",
        "continue", "keep going", "more practice", "another set",
        "next questions", "give more", "more questions please",
        "continue giving questions"
    ],
    "explain_answer": [
        "explain this", "why is this the answer", "explain the concept",
        "how to solve this", "explain option a", "why option b is correct",
        "explain the solution", "how did you get that", "show working",
        "explain step by step"
    ],
    "question_answer": [
        "what is the answer", "check my answer", "is this correct",
        "answer check cheyyi", "this is my answer", "i answered {subject}"
    ],
    "assignment": [
        "help with assignment", "assignment due tomorrow", "pending assignment",
        "assignment list", "add assignment", "i have assignment in {subject}",
        "assignment complete cheyyi", "assignment submit cheyyi"
    ],
    "notes": [
        "help with notes", "create notes for {subject}", "notes for {topic}",
        "show my notes", "notes chupinchu", "save notes",
        "i want to make notes", "revision notes"
    ],

    # ── BOOKS ──
    "open_books": [
        "open books", "show my books", "books ekkada unnayi",
        "where are my books", "show study materials", "i want to read pdf",
        "open pdfs", "show books", "books chupinchu", "open library",
        "show reference books", "go to books", "navigate to books"
    ],
    "books_by_exam": [
        "show books for {exam}", "books for {exam} preparation",
        "recommend books for {exam}", "{exam} books suggest cheyyi",
        "{exam} ki books suggest karo", "what books for {exam}",
        "books for banking", "books for upsc", "books for police si"
    ],
    "books_by_subject": [
        "books for {subject}", "recommend {subject} books",
        "{subject} books suggest cheyyi", "best books for {subject}",
        "what books to read for {subject}"
    ],

    # ── PROGRESS / ANALYTICS ──
    "show_progress": [
        "show my progress", "how am i doing?", "how is my progress",
        "progress chupinchu", "what is my score", "show my marks",
        "accuracy enhta", "study history", "performance analysis",
        "show analytics", "my performance", "how many questions i got right",
        "my accuracy percentage", "overall progress",
        "nenu em chala chadivanu", "study stats", "performance report",
        "naku marks chupinchu", "score chupinchu"
    ],
    "study_history": [
        "show study history", "what did i study yesterday", "past sessions",
        "previous study sessions", "show history", "study log",
        "yesterday study", "last week study history"
    ],
    "marks": [
        "my marks", "show marks", "marks chupinchu", "what are my marks",
        "marks kitne mile", "percentage kya raha"
    ],
    "score": [
        "my score", "score chupinchu", "total score", "exam score",
        "test score", "quiz score", "accuracy score"
    ],
    "accuracy": [
        "my accuracy", "accuracy chupinchu", "how accurate am i",
        "mcq accuracy", "quiz accuracy", "test accuracy percentage"
    ],
    "performance": [
        "show performance", "performance report", "analyze my performance",
        "subject wise performance", "performance analytics", "track performance"
    ],
    "exam_date": [
        "set exam date", "my exam date", "add exam date",
        "when is my exam", "exam date add cheyyi", "exam on {date}",
        "upcoming exam date"
    ],
    "deadline": [
        "assignment deadline", "submission deadline", "deadline chupinchu",
        "when is deadline", "deadline add cheyyi", "upcoming deadlines"
    ],

    # ── GOALS ──
    "goal": [
        "my study goal", "set goal", "add goal", "goal chupinchu",
        "show goals", "what is my goal", "goal achieve cheyyi",
        "i want to score {num}%", "my target is {num}%"
    ],
    "motivation": [
        "i am stressed", "exam stress", "i can't focus", "give me motivation",
        "i am procrastinating", "how to concentrate", "i feel lazy to study",
        "motivate me", "i am demotivated", "i want to give up",
        "i am failing", "padne ka mann nahi", "chadavali aasaga ledu",
        "nenu very stressed ga unnanu", "exam anxiety",
        "how to deal with pressure", "student stress help",
        "i feel hopeless", "i can't do this", "give me energy"
    ],
    "productivity": [
        "how to be more productive", "productivity tips", "study efficiently",
        "study smarter not harder", "time management tips",
        "how to focus while studying", "best study techniques",
        "improve concentration", "study tips"
    ],

    # ── PROFILE / SETTINGS ──
    "profile": [
        "open profile", "my account", "user profile", "edit profile",
        "show profile", "profile chupinchu", "my details", "update profile"
    ],
    "settings": [
        "open settings", "app settings", "change settings",
        "notification settings", "language settings", "settings chupinchu"
    ],
    "language_change": [
        "change language to telugu", "change to hindi", "language change karo",
        "telugu lo maat karo", "set language to english",
        "app language change cheyyi", "language preference"
    ],
    "reminder": [
        "set reminder", "add reminder", "remind me to study",
        "study reminder", "exam reminder", "reminder add cheyyi",
        "remind me at {time}", "set alarm for study"
    ],
    "notification": [
        "notification settings", "turn off notifications", "enable notifications",
        "notification chupinchu", "push notification settings"
    ],

    # ── NAVIGATION (APP CONTROL) ──
    "open_dashboard": [
        "open dashboard", "go to home", "show dashboard", "home screen",
        "go to main screen", "back to home", "dashboard chupinchu",
        "home page kholo", "go home"
    ],
    "open_timetable": [
        "open timetable", "go to timetable screen", "show timetable page",
        "navigate to timetable", "timetable screen open cheyyi",
        "go to schedule", "open schedule screen"
    ],
    "open_exams": [
        "open exams", "go to tests", "open mcqs page", "go to exam section",
        "exam screen open cheyyi", "open test section", "navigate to exams",
        "go to quiz section"
    ],
    "open_books_nav": [
        "go to library", "open pdfs page", "navigate to books section",
        "book screen open cheyyi", "library open cheyyi"
    ],
    "open_progress": [
        "open progress", "go to progress screen", "show analytics page",
        "progress screen open cheyyi", "navigate to analytics",
        "performance screen kholo"
    ],
    "open_profile_nav": [
        "go to profile", "open my account", "navigate to profile",
        "profile screen open cheyyi", "go to user profile"
    ],
    "open_settings_nav": [
        "navigate to settings", "go to app settings", "settings screen open cheyyi"
    ],
    "start_study_session_nav": [
        "start studying {subject}", "begin {subject} session",
        "open {subject} study mode", "let's study {subject}",
        "start {subject} class", "study {subject} now"
    ],

    # ── ACADEMIC RISK ──
    "academic_risk": [
        "i have exam tomorrow and haven't studied", "exam is tomorrow i am not prepared",
        "my exam is tomorrow", "i am completely behind", "i cannot complete my syllabus",
        "i am failing {subject}", "i don't understand anything",
        "i have no time left", "exam kal hai kuch nahi padha",
        "repu exam undhi em chadavali", "i failed the exam",
        "i am going to fail", "i can't do it", "i am very behind in studies",
        "syllabus complete avvadam ledu", "i have 2 days for exam",
        "only 1 day left for exam", "exam is next week not studied anything"
    ],
}

# ─── VOCABULARY ──────────────────────────────────────────────────────────────
SUBJECTS = [
    "maths", "math", "mathematics", "physics", "phy", "chemistry", "chem",
    "biology", "bio", "computer science", "cs", "cse", "programming", "coding",
    "english", "history", "geography", "geo", "polity", "economics",
    "general knowledge", "gk", "current affairs", "aptitude", "reasoning",
    "logical reasoning", "dbms", "database", "operating systems", "os",
    "computer networks", "cn", "networking", "ai", "artificial intelligence",
    "machine learning", "ml", "data structures", "algorithms", "social studies",
    "science", "general science"
]

EXAMS = [
    "police si", "groups", "banking", "railway", "school exam", "college exam",
    "competitive exam", "midterms", "finals", "ssc", "rrb", "ibps",
    "upsc", "appsc", "tspsc", "jee", "jee main", "jee advanced", "neet",
    "group 1", "group 2", "group 4", "bank po", "bank clerk", "ibps po",
    "ssc cgl", "ssc chsl", "rrb ntpc", "semester exam", "board exam",
    "civil services", "ias exam"
]

TIMES = [
    "today", "tomorrow", "tmrw", "tmr", "next week", "next month",
    "this weekend", "in 2 days", "tonight", "now", "yesterday",
    "next monday", "next sunday", "this morning", "this evening"
]

NUMBERS = ["5", "10", "15", "20", "25", "30", "50", "100", "200", "500", "1000"]
DATES = ["August 25", "September 1", "October 10", "December 15", "next month"]
TOPICS = [
    "algebra", "calculus", "geometry", "trigonometry", "mechanics",
    "organic chemistry", "data structures", "algorithms", "dbms basics",
    "networking fundamentals", "indian history", "polity", "geography"
]
DURATIONS = ["1 hour", "2 hours", "3 hours", "30 minutes", "45 minutes", "90 minutes"]

SLANG_SUFFIXES = [
    "", " plz", " please", " bro", " fast", " now", " ivvu", " kavali",
    " please yaar", " bhai", " na", " boss", " sir", " madam"
]

# Telugu-English mixed examples (romanized Telugu)
TELUGU_MIXED = [
    ("naaku {subject} chala weak undhi timetable lo ekkuva time ivvu",
     "weak_subject"),
    ("repu exam undhi em chadavali", "academic_risk"),
    ("ee roju em chadavali cheppu", "what_to_study"),
    ("naku {subject} questions ivvu", "generate_questions"),
    ("nenu {subject} chadivanu ipudu em chadavali", "what_to_study"),
    ("timetable chupinchu", "view_timetable"),
    ("naku manci timetable ivvu", "create_timetable"),
    ("{subject} weak ga undhi help cheyyi", "weak_subject"),
    ("progress chupinchu", "show_progress"),
    ("exam ki preparation cheyyi", "exam_preparation"),
    ("naku {exam} ki tayari cheyyandam ela", "exam_preparation"),
    ("nenu chala stressed ga unnanu motivate cheyyi", "motivation"),
    ("books ekkada unnayi", "open_books"),
    ("study history chupinchu", "study_history"),
    ("ee vaaram timetable ivvu", "weekly_schedule"),
    ("naku {num} questions kavali {subject} lo", "generate_questions"),
    ("repu timetable lo {subject} ki ekkuva time pettu", "update_timetable"),
    ("marks entayyo cheppu", "marks"),
    ("accuracy chupinchu", "accuracy"),
    ("timer start cheyyi", "start_timer"),
]

# Hindi-English mixed examples
HINDI_MIXED = [
    ("kal exam hai kuch nahi padha", "academic_risk"),
    ("aaj kya padhna chahiye", "what_to_study"),
    ("mujhe {subject} mein help chahiye", "weak_subject"),
    ("{subject} mein weak hoon", "weak_subject"),
    ("timetable bana do", "create_timetable"),
    ("mera progress dikhao", "show_progress"),
    ("{exam} ki tayari kaise karein", "exam_preparation"),
    ("padne ka mann nahi motivate karo", "motivation"),
    ("books kahan hain", "open_books"),
    ("timer shuru karo", "start_timer"),
    ("mujhe {num} questions chahiye {subject} ke", "generate_questions"),
    ("schedule dekho", "view_timetable"),
    ("timetable update karo", "update_timetable"),
]

# Tamil-English mixed examples
TAMIL_MIXED = [
    ("enakku {subject} puriyavillai help pannu", "weak_subject"),
    ("enna padikanum today", "what_to_study"),
    ("exam schedule kaadao", "exam_schedule"),
    ("progress paaru", "show_progress"),
    ("timetable podu", "create_timetable"),
    ("questions kodu {subject}", "generate_questions"),
]

# Typo variants
TYPOS = {
    "timetable": ["timtable", "time table", "timetablee", "timetabble", "timtbl"],
    "questions": ["qustions", "quesions", "ques", "qs", "mcqs", "questins"],
    "mathematics": ["maths", "matths", "mats", "mathemaics", "mathamatics"],
    "please": ["plz", "pls", "pleas", "pleese"],
    "give": ["giv", "gv", "gimme", "givme"],
    "schedule": ["schedul", "schedle", "schdule", "scehdule"],
    "progress": ["progres", "progrss", "progree"],
    "show": ["shw", "shoow", "sho"],
    "open": ["opn", "opn", "ope"],
    "create": ["creat", "crete", "crreate"],
    "generate": ["genrate", "genarate", "generat"],
    "study": ["stdy", "stuudy", "stuady"],
    "exam": ["exm", "exaam", "eaxm"],
    "books": ["boks", "bucks", "boooks"],
}

def apply_typos(phrase):
    for correct, typo_list in TYPOS.items():
        if correct in phrase.lower() and random.random() < 0.25:
            idx = phrase.lower().find(correct)
            phrase = phrase[:idx] + random.choice(typo_list) + phrase[idx + len(correct):]
    return phrase

def fill_placeholders(phrase):
    if "{subject}" in phrase:
        phrase = phrase.replace("{subject}", random.choice(SUBJECTS))
    if "{exam}" in phrase:
        phrase = phrase.replace("{exam}", random.choice(EXAMS))
    if "{time}" in phrase:
        phrase = phrase.replace("{time}", random.choice(TIMES))
    if "{num}" in phrase:
        phrase = phrase.replace("{num}", random.choice(NUMBERS))
    if "{date}" in phrase:
        phrase = phrase.replace("{date}", random.choice(DATES))
    if "{topic}" in phrase:
        phrase = phrase.replace("{topic}", random.choice(TOPICS))
    if "{duration}" in phrase:
        phrase = phrase.replace("{duration}", random.choice(DURATIONS))
    return phrase

def generate_dataset():
    os.makedirs(DATASET_DIR, exist_ok=True)
    csv_path = os.path.join(DATASET_DIR, "intents.csv")

    unique_dataset = set()

    print("=" * 60)
    print("StudyTime AI — NLP Dataset Generator")
    print("=" * 60)
    print(f"Total intents: {len(INTENT_TEMPLATES)}")
    print("Generating base templates...")

    # 1. Exhaustive permutations of templates
    for intent, phrases in INTENT_TEMPLATES.items():
        for phrase in phrases:
            for _ in range(180):
                gen_phrase = fill_placeholders(phrase)
                gen_phrase = apply_typos(gen_phrase)
                if random.random() < 0.2:
                    gen_phrase += random.choice(SLANG_SUFFIXES)
                gen_phrase = " ".join(gen_phrase.lower().split())
                unique_dataset.add((gen_phrase, intent))

    print(f"Base generation: {len(unique_dataset)} examples")

    # 2. Multilingual mixed examples
    for phrase_template, intent in TELUGU_MIXED:
        for _ in range(50):
            phrase = fill_placeholders(phrase_template)
            phrase = " ".join(phrase.lower().split())
            unique_dataset.add((phrase, intent))

    for phrase_template, intent in HINDI_MIXED:
        for _ in range(50):
            phrase = fill_placeholders(phrase_template)
            phrase = " ".join(phrase.lower().split())
            unique_dataset.add((phrase, intent))

    for phrase_template, intent in TAMIL_MIXED:
        for _ in range(40):
            phrase = fill_placeholders(phrase_template)
            phrase = " ".join(phrase.lower().split())
            unique_dataset.add((phrase, intent))

    print(f"After multilingual: {len(unique_dataset)} examples")

    # 2.5 Confusion-breaking examples (targeted oversampling for weak intents)
    confusion_breakers = {
        "biology": ["biology subject", "human anatomy", "botany zoology", "biology syllabus", "biology textbook", "botany", "zoology", "plant cell", "animal cell", "biology notes", "biology topics", "study biology"],
        "neet": ["neet ug exam", "national eligibility cum entrance test", "medical entrance exam", "aiims entrance", "neet preparation", "neet score", "neet rank", "neet cutoff", "neet medical exam", "crack neet"],
        "exam_date": ["when is my exam", "what is the date of exam", "exam kab hai", "date of the exam", "on which date is the exam", "exam ki date kya hai", "exam date batao", "what date is the test", "when is the exam"],
        "exam_schedule": ["show full exam schedule", "give me the exam timetable", "when are all my exams", "exam routine", "exam schedule chupinchu", "exam time table dikhao", "list all exam dates", "exam calendar"],
        "daily_schedule": ["what should i do today", "my plan for today", "today's daily schedule", "aaj ka schedule", "ee roju em chadavali", "show today's plan", "what to study today", "daily routine today", "aaj ka plan"],
        "view_timetable": ["open my timetable", "show my entire timetable", "view timetable", "timetable dikhao", "display timetable", "see timetable", "my study schedule", "open schedule viewer", "what is my schedule"],
        "open_timetable": ["navigate to timetable", "go to timetable page", "open timetable screen", "timetable section please", "take me to timetable", "switch to timetable", "open the timetable app tab", "go to schedule page"],
        "si_exam": ["sub inspector exam", "si police exam", "sub inspector police", "si physical test", "si mains", "si prelims", "police sub inspector", "tslprb si", "apprb si", "si preparation"],
        "police_exam": ["police constable exam", "constable test", "police force exam", "general police exam", "police department exam", "join police exam", "police jobs exam", "ts police constable", "ap police constable"],
        "performance": ["how is my performance", "am i doing good or bad", "evaluate my performance", "performance report", "how well am i studying", "am i improving", "my study performance", "performance eval"],
        "show_progress": ["show my progress chart", "open progress screen", "how much progress", "progress bar", "overall progress analytics", "progress tracking", "my progress stats", "view progress"]
    }
    for intent, phrases in confusion_breakers.items():
        for phrase in phrases:
            for _ in range(150):  # Heavily oversample
                unique_dataset.add((phrase, intent))
                # Add typos and slangs
                mod_phrase = apply_typos(phrase)
                if random.random() < 0.3:
                    mod_phrase += random.choice(SLANG_SUFFIXES)
                unique_dataset.add((" ".join(mod_phrase.lower().split()), intent))

    # 3. Scale up to 25,000+
    intent_keys = list(INTENT_TEMPLATES.keys())
    while len(unique_dataset) < 25000:
        intent = random.choice(intent_keys)
        phrase = random.choice(INTENT_TEMPLATES[intent])
        phrase = fill_placeholders(phrase)
        phrase = apply_typos(phrase)

        if random.random() < 0.3:
            phrase += random.choice(SLANG_SUFFIXES)

        # Randomly add greeting prefix to some examples (teaches model to ignore prefixes)
        if intent not in ("greeting", "goodbye") and random.random() < 0.15:
            prefix = random.choice(["hi ", "hello ", "hey ", "bro ", "excuse me "])
            phrase = prefix + phrase

        phrase = " ".join(phrase.lower().split())
        unique_dataset.add((phrase, intent))

    # 4. Write to CSV
    dataset_list = list(unique_dataset)
    random.shuffle(dataset_list)

    with open(csv_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(["text", "intent"])
        writer.writerows(dataset_list)

    # 5. Print stats
    from collections import Counter
    intent_counts = Counter([row[1] for row in dataset_list])
    print(f"\n{'=' * 60}")
    print(f"Total examples generated: {len(dataset_list)}")
    print(f"Total unique intents:     {len(intent_counts)}")
    print(f"\nTop 10 intents by sample count:")
    for intent, count in intent_counts.most_common(10):
        print(f"  {intent:<35} {count:>5} examples")
    print(f"\nDataset saved to: {csv_path}")
    print("=" * 60)

    return csv_path

if __name__ == "__main__":
    generate_dataset()
