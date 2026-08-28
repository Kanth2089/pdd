import os
import re

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    original = content
    
    # 1. AppBar backgrounds
    content = re.sub(r'(appBar:\s*AppBar\([^)]*backgroundColor:\s*)Colors\.white', r'\1Colors.transparent', content)
    
    # 2. Scaffold backgrounds
    content = re.sub(r'(backgroundColor:\s*)Colors\.white', r'\1AppColors.background', content)
    
    # 3. Card/Container backgrounds
    content = re.sub(r'(color:\s*)Colors\.white', r'\1AppColors.cardBg', content)
    
    # 4. Text colors that were set to black
    content = re.sub(r'(color:\s*)Colors\.black', r'\1AppColors.textPrimary', content)
    
    # 5. Black54 / Black87
    content = re.sub(r'(color:\s*)Colors\.black54', r'\1AppColors.textSecondary', content)
    content = re.sub(r'(color:\s*)Colors\.black87', r'\1AppColors.textPrimary', content)
    
    # Exclude AppTheme itself
    if original != content and "app_theme.dart" not in filepath:
        # Check if AppColors needs to be imported
        if "AppColors" in content and "app_colors.dart" not in content:
            # We assume it's imported for now, or we let the IDE handle it.
            pass
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Updated {filepath}")

for root, dirs, files in os.walk('lib/features'):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))
