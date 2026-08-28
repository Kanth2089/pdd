import os
import re

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    if "AppColors" in content and "app_colors.dart" not in content:
        # Calculate depth
        parts = filepath.replace('\\', '/').split('/')
        # filepath: lib/features/auth/presentation/screens/login_screen.dart
        # features is at index 1.
        depth = len(parts) - 2
        import_path = "../" * depth + "core/constants/app_colors.dart"
        
        import_stmt = f"import '{import_path}';\n"
        
        # Insert after the first import
        content = re.sub(r'^(import.*?;\n)', r'\1' + import_stmt, content, count=1, flags=re.MULTILINE)
        
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Added import to {filepath}")

for root, dirs, files in os.walk('lib/features'):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))
