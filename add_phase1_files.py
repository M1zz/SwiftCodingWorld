#!/usr/bin/env python3
"""Add Phase 1 files to Xcode project"""

import re
import hashlib

def generate_uuid(name):
    hash_obj = hashlib.md5(name.encode())
    return hash_obj.hexdigest()[:24].upper()

project_file = "SwiftCodingWorld.xcodeproj/project.pbxproj"
with open(project_file, 'r') as f:
    content = f.read()

new_files = [
    {'name': 'StorySystem.swift', 'file_ref_id': generate_uuid('StorySystem_ref'), 'build_file_id': generate_uuid('StorySystem_build')},
    {'name': 'StoryViews.swift', 'file_ref_id': generate_uuid('StoryViews_ref'), 'build_file_id': generate_uuid('StoryViews_build')},
    {'name': 'WorldEditor.swift', 'file_ref_id': generate_uuid('WorldEditor_ref'), 'build_file_id': generate_uuid('WorldEditor_build')},
]

# Filter out already existing files
new_files = [f for f in new_files if f['name'] not in content]

if not new_files:
    print("All files already in project")
    exit(0)

# Add PBXBuildFile
build_section = "/* Begin PBXBuildFile section */"
entries = [f"\t\t{f['build_file_id']} /* {f['name']} in Sources */ = {{isa = PBXBuildFile; fileRef = {f['file_ref_id']} /* {f['name']} */; }};" for f in new_files]
pos = content.find(build_section) + len(build_section)
content = content[:pos] + '\n' + '\n'.join(entries) + content[pos:]

# Add PBXFileReference
ref_section = "/* Begin PBXFileReference section */"
entries = [f"\t\t{f['file_ref_id']} /* {f['name']} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {f['name']}; sourceTree = \"<group>\"; }};" for f in new_files]
pos = content.find(ref_section) + len(ref_section)
content = content[:pos] + '\n' + '\n'.join(entries) + content[pos:]

# Add to main group
group_pattern = r'(E8FFF0012B000001 /\* SwiftCodingWorld \*/ = \{\s*isa = PBXGroup;\s*children = \()'
match = re.search(group_pattern, content)
if match:
    pos = match.end()
    refs = '\n' + '\n'.join([f"\t\t\t\t{f['file_ref_id']} /* {f['name']} */," for f in new_files])
    content = content[:pos] + refs + content[pos:]

# Add to Sources build phase
sources_pattern = r'(E8FFFE002B000001 /\* Sources \*/ = \{\s*isa = PBXSourcesBuildPhase;[^}]*files = \()'
match = re.search(sources_pattern, content)
if match:
    pos = match.end()
    sources = '\n' + '\n'.join([f"\t\t\t\t{f['build_file_id']} /* {f['name']} in Sources */," for f in new_files])
    content = content[:pos] + sources + content[pos:]

with open(project_file, 'w') as f:
    f.write(content)

print("✅ Added files:")
for f in new_files:
    print(f"  - {f['name']}")
