#!/usr/bin/env python3
"""
Script to add LessonSystem.swift and LessonViews.swift to Xcode project
"""

import re
import uuid
import hashlib

def generate_uuid(name):
    """Generate a deterministic UUID-like string from a name"""
    hash_obj = hashlib.md5(name.encode())
    return hash_obj.hexdigest()[:24].upper()

# Read the project file
project_file = "SwiftCodingWorld.xcodeproj/project.pbxproj"
with open(project_file, 'r') as f:
    content = f.read()

# New files to add
new_files = [
    {
        'name': 'LessonSystem.swift',
        'path': 'LessonSystem.swift',
        'file_ref_id': generate_uuid('LessonSystem.swift_ref'),
        'build_file_id': generate_uuid('LessonSystem.swift_build')
    },
    {
        'name': 'LessonViews.swift',
        'path': 'LessonViews.swift',
        'file_ref_id': generate_uuid('LessonViews.swift_ref'),
        'build_file_id': generate_uuid('LessonViews.swift_build')
    }
]

# Check if files already exist
for file in new_files:
    if file['name'] in content:
        print(f"⚠️ {file['name']} already exists in project, skipping...")
        new_files.remove(file)

if not new_files:
    print("No new files to add")
    exit(0)

# 1. Add PBXBuildFile entries
build_file_section = "/* Begin PBXBuildFile section */"
build_file_entries = []
for file in new_files:
    entry = f"\t\t{file['build_file_id']} /* {file['name']} in Sources */ = {{isa = PBXBuildFile; fileRef = {file['file_ref_id']} /* {file['name']} */; }};"
    build_file_entries.append(entry)

# Insert after the section marker
insert_pos = content.find(build_file_section) + len(build_file_section)
content = content[:insert_pos] + '\n' + '\n'.join(build_file_entries) + content[insert_pos:]

# 2. Add PBXFileReference entries  
file_ref_section = "/* Begin PBXFileReference section */"
file_ref_entries = []
for file in new_files:
    entry = f"\t\t{file['file_ref_id']} /* {file['name']} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {file['name']}; sourceTree = \"<group>\"; }};"
    file_ref_entries.append(entry)

insert_pos = content.find(file_ref_section) + len(file_ref_section)
content = content[:insert_pos] + '\n' + '\n'.join(file_ref_entries) + content[insert_pos:]

# 3. Add to main group (SwiftCodingWorld group)
# Find the main group's children array
main_group_pattern = r'(E8FFF0012B000001 /\* SwiftCodingWorld \*/ = \{\s*isa = PBXGroup;\s*children = \()'
match = re.search(main_group_pattern, content)

if match:
    insert_pos = match.end()
    new_refs = '\n' + '\n'.join([f"\t\t\t\t{file['file_ref_id']} /* {file['name']} */," for file in new_files])
    content = content[:insert_pos] + new_refs + content[insert_pos:]

# 4. Add to PBXSourcesBuildPhase
sources_pattern = r'(E8FFFE002B000001 /\* Sources \*/ = \{\s*isa = PBXSourcesBuildPhase;[^}]*files = \()'
match = re.search(sources_pattern, content)

if match:
    insert_pos = match.end()
    new_sources = '\n' + '\n'.join([f"\t\t\t\t{file['build_file_id']} /* {file['name']} in Sources */," for file in new_files])
    content = content[:insert_pos] + new_sources + content[insert_pos:]

# Write the updated project file
with open(project_file, 'w') as f:
    f.write(content)

print("✅ Xcode project updated successfully!")
print("Added files:")
for file in new_files:
    print(f"  - {file['path']}")
