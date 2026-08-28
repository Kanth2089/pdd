import os
import re

def fix_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
        
    original = content
    content = re.sub(r'AppColors\.cardBg(\d+)', r'Colors.white\1', content)
    content = re.sub(r'AppColors\.textPrimary(\d+)', r'Colors.black\1', content)
    content = re.sub(r'AppColors\.background(\d+)', r'Colors.white\1', content)
    content = re.sub(r'AppColors\.transparent(\d+)', r'Colors.white\1', content)
    
    if original != content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Fixed {filepath}")

for root, dirs, files in os.walk('lib/features'):
    for file in files:
        if file.endswith('.dart'):
            fix_file(os.path.join(root, file))
