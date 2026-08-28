import csv
import random

categories = ['Police / SI', 'Railway', 'Banking', 'SSC', 'State Government Groups']
subjects = ['Indian History', 'Indian Geography', 'Indian Polity', 'General Science', 'Aptitude']

questions = []
for i in range(250):
    cat = random.choice(categories)
    sub = random.choice(subjects)
    q = {
        'category': cat,
        'subject': sub,
        'topic': f'{sub} Basics',
        'difficulty': random.choice(['Easy', 'Medium', 'Hard']),
        'question': f'Sample {sub} question {i} for {cat} exam?',
        'option_a': 'Option A',
        'option_b': 'Option B',
        'option_c': 'Option C',
        'option_d': 'Option D',
        'correct_answer': random.choice(['A', 'B', 'C', 'D']),
        'explanation': f'This is a sample explanation for {sub}.',
        'language': 'English'
    }
    questions.append(q)

with open('dataset/exam_questions.csv', 'w', newline='', encoding='utf-8') as f:
    writer = csv.DictWriter(f, fieldnames=questions[0].keys())
    writer.writeheader()
    writer.writerows(questions)

print("Generated 250 seed questions in dataset/exam_questions.csv")
