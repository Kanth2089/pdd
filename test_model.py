import sys
sys.path.insert(0, 'c:/xampp_new1/htdocs/studyapp')
from ai_engine.inference.model_loader import get_model_loader

loader = get_model_loader()
print('Model loaded:', loader.is_loaded)
print('Status:', loader.get_status())
print()

tests = [
    'naaku maths weak undhi timetable lo ekkuva time pettu',
    'repu exam undhi em chadavali',
    'give me 50 police si questions',
    'show my progress',
    'open timetable',
    'hello good morning',
    'what is the weather today',
    'kal exam hai kuch nahi padha',
    'create timetable for today',
    'motivate me i am stressed',
]
print('Test predictions:')
for t in tests:
    intent, conf = loader.predict(t)
    print(f'  [{conf:.2f}] "{t[:55]}" -> {intent}')
