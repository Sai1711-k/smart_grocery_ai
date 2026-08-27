import os
import re

lib_dir = os.path.join(os.getcwd(), 'lib')
package_name = 'smart_grocery_ai'

# Map basename to relative path from lib
file_map = {}
duplicate_names = set()

for root, _, files in os.walk(lib_dir):
    for file in files:
        if file.endswith('.dart'):
            rel_path = os.path.relpath(os.path.join(root, file), lib_dir)
            rel_path = rel_path.replace('\\', '/')
            if file in file_map:
                duplicate_names.add(file)
            else:
                file_map[file] = rel_path

print("Duplicates:", duplicate_names)

# Function to fix imports
import_pattern = re.compile(r"^(import|export)\s+['\"](\.\.?/[^'\"]+)['\"](.*);", re.MULTILINE)

changed_files = 0

for root, _, files in os.walk(lib_dir):
    for file in files:
        if file.endswith('.dart'):
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            
            def replace_import(match):
                keyword = match.group(1)
                old_path = match.group(2)
                suffix = match.group(3)
                
                basename = os.path.basename(old_path)
                
                # Special cases or duplicates can be handled here
                # But for general files:
                if basename in file_map and basename not in duplicate_names:
                    new_path = f"package:{package_name}/{file_map[basename]}"
                    return f"{keyword} '{new_path}'{suffix};"
                else:
                    print(f"Could not automatically resolve: {old_path} in {file}")
                    return match.group(0)

            new_content = import_pattern.sub(replace_import, content)
            
            if new_content != content:
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                changed_files += 1

print(f"Fixed imports in {changed_files} files.")
