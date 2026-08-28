import json

INTENTS_PATH = r'c:\xampp_new1\htdocs\studyapp\ai_engine\dataset\intents.json'

with open(INTENTS_PATH, 'r', encoding='utf-8') as f:
    data = json.load(f)

# Augment every intent to have at least 30 patterns
for intent_obj in data['intents']:
    base = list(intent_obj['patterns'])
    target = 30
    extras = [
        "{p} please",
        "can you help me with {p}",
        "I need to {p}",
        "tell me how to {p}",
        "I want to {p}",
        "{p} cheyali",
        "{p} chupinchu",
        "help me {p}",
    ]
    i = 0
    while len(intent_obj['patterns']) < target:
        template = extras[i % len(extras)]
        p = base[i % len(base)].lower()
        new_pattern = template.replace('{p}', p)
        if new_pattern not in intent_obj['patterns']:
            intent_obj['patterns'].append(new_pattern)
        i += 1

with open(INTENTS_PATH, 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=4)

total = sum(len(intent_obj['patterns']) for intent_obj in data['intents'])
num_intents = len(data['intents'])
print("Total patterns:", total, "| Intents:", num_intents)
