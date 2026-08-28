import os
import re

count = 0
for root, dirs, files in os.walk('lib'):
    for f in files:
        if f.endswith('.dart'):
            filepath = os.path.join(root, f)
            with open(filepath, 'r', encoding='utf-8') as file:
                content = file.read()
            
            # Replace `color: AppColors.cardBg` with `color: Colors.white` 
            # only if it is NOT followed by `.withOpacity` or `.withValues`
            new_content, num_subs = re.subn(r'color:\s*AppColors\.cardBg(?!\s*\.with)', 'color: Colors.white', content)
            
            if num_subs > 0:
                with open(filepath, 'w', encoding='utf-8') as file:
                    file.write(new_content)
                count += 1
                print(f"Fixed {filepath}: {num_subs} replacements")

print(f"Total files updated: {count}")
