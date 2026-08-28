import mysql.connector

db = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database="pdd"
)
cursor = db.cursor(dictionary=True)

cursor.execute("SELECT id, question FROM exam_questions")
rows = cursor.fetchall()

subjects_keywords = {
    "Mathematics": ["square", "calculate", "x =", "y =", "algebra", "+", "-", "*", "/", "%", "ratio", "fraction", "speed", "distance", "average", "profit", "loss"],
    "Polity": ["article", "constitution", "president", "chief justice", "amendment", "schedule", "fundamental rights", "parliament", "lok sabha", "rajya sabha", "governor", "minister"],
    "Geography": ["river", "mountain", "capital", "ocean", "sea", "continent", "country", "earth", "planet", "soil", "forest", "monsoon", "equator", "latitude", "longitude", "island"],
    "History": ["dynasty", "empire", "war", "battle", "king", "queen", "movement", "gandhi", "independence", "revolt", "civilization", "mughal", "maurya", "british", "treaty"],
    "Science": ["physics", "chemistry", "biology", "atom", "molecule", "cell", "force", "energy", "velocity", "acceleration", "acid", "base", "gas", "liquid", "solid", "vitamin", "disease", "organ"],
    "Computer Science": ["computer", "software", "hardware", "internet", "network", "programming", "database", "sql", "html", "css", "java", "python", "memory", "ram", "cpu"]
}

updated_count = 0
for row in rows:
    q_text = row['question'].lower()
    assigned_subject = "General"
    
    for subj, keywords in subjects_keywords.items():
        if any(kw in q_text for kw in keywords):
            assigned_subject = subj
            break
            
    if assigned_subject != "General":
        cursor.execute("UPDATE exam_questions SET subject = %s WHERE id = %s", (assigned_subject, row['id']))
        updated_count += 1

db.commit()
print(f"Assigned subjects to {updated_count} questions out of {len(rows)}.")
cursor.close()
db.close()
