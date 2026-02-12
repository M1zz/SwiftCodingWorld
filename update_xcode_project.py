#!/usr/bin/env python3
"""
Script to add new Swift files to Xcode project
"""

import re

# Read the project file
project_file = "SwiftCodingWorld.xcodeproj/project.pbxproj"
with open(project_file, 'r') as f:
    content = f.read()

# New files to add with their UUIDs
new_files = [
    {
        'name': 'ProjectModel.swift',
        'path': 'Shared/Models/ProjectModel.swift',
        'file_ref_id': 'E800000A2B000001',
        'build_file_id': 'E800000B2B000001'
    },
    {
        'name': 'ProjectsHomeView.swift',
        'path': 'ProjectsHomeView.swift',
        'file_ref_id': 'E800000C2B000001',
        'build_file_id': 'E800000D2B000001'
    },
    {
        'name': 'StageSelectionView.swift',
        'path': 'StageSelectionView.swift',
        'file_ref_id': 'E800000E2B000001',
        'build_file_id': 'E800000F2B000001'
    },
    {
        'name': 'CodingWorldGameView.swift',
        'path': 'Games/CodingWorld/CodingWorldGameView.swift',
        'file_ref_id': 'E80000102B000001',
        'build_file_id': 'E80000112B000001'
    }
]

# Groups
groups = {
    'Shared': 'E80000122B000001',
    'Models': 'E80000132B000001',
    'Games': 'E80000142B000001',
    'CodingWorld': 'E80000152B000001'
}

# 1. Add PBXBuildFile entries
build_file_section = "/* Begin PBXBuildFile section */"
build_file_end = "/* End PBXBuildFile section */"

build_file_entries = []
for file in new_files:
    entry = f"\t\t{file['build_file_id']} /* {file['name']} in Sources */ = {{isa = PBXBuildFile; fileRef = {file['file_ref_id']} /* {file['name']} */; }};"
    build_file_entries.append(entry)

# Find the position to insert
build_file_match = re.search(f"{build_file_section}.*?{build_file_end}", content, re.DOTALL)
if build_file_match:
    section_content = build_file_match.group(0)
    # Insert before the end marker
    new_section = section_content.replace(build_file_end, '\n'.join(build_file_entries) + '\n' + build_file_end)
    content = content.replace(section_content, new_section)

# 2. Add PBXFileReference entries
file_ref_section = "/* Begin PBXFileReference section */"
file_ref_end = "/* End PBXFileReference section */"

file_ref_entries = []
for file in new_files:
    entry = f"\t\t{file['file_ref_id']} /* {file['name']} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {file['name']}; sourceTree = \"<group>\"; }};"
    file_ref_entries.append(entry)

file_ref_match = re.search(f"{file_ref_section}.*?{file_ref_end}", content, re.DOTALL)
if file_ref_match:
    section_content = file_ref_match.group(0)
    new_section = section_content.replace(file_ref_end, '\n'.join(file_ref_entries) + '\n' + file_ref_end)
    content = content.replace(section_content, new_section)

# 3. Add group structure
group_section_pattern = r'E8FFF0012B000001 /\* SwiftCodingWorld \*/ = \{.*?children = \((.*?)\);'
group_match = re.search(group_section_pattern, content, re.DOTALL)

if group_match:
    children_content = group_match.group(1)

    # Add new groups and files
    new_children = f"""{children_content}
\t\t\t\t{groups['Shared']} /* Shared */,
\t\t\t\t{groups['Games']} /* Games */,
\t\t\t\tE800000C2B000001 /* ProjectsHomeView.swift */,
\t\t\t\tE800000E2B000001 /* StageSelectionView.swift */,"""

    content = content.replace(
        f"children = ({children_content});",
        f"children = ({new_children}\n\t\t\t);"
    )

# Add new group definitions before /* End PBXGroup section */
new_groups = f"""		{groups['Shared']} /* Shared */ = {{
			isa = PBXGroup;
			children = (
				{groups['Models']} /* Models */,
			);
			path = Shared;
			sourceTree = "<group>";
		}};
		{groups['Models']} /* Models */ = {{
			isa = PBXGroup;
			children = (
				E800000A2B000001 /* ProjectModel.swift */,
			);
			path = Models;
			sourceTree = "<group>";
		}};
		{groups['Games']} /* Games */ = {{
			isa = PBXGroup;
			children = (
				{groups['CodingWorld']} /* CodingWorld */,
			);
			path = Games;
			sourceTree = "<group>";
		}};
		{groups['CodingWorld']} /* CodingWorld */ = {{
			isa = PBXGroup;
			children = (
				E80000102B000001 /* CodingWorldGameView.swift */,
			);
			path = CodingWorld;
			sourceTree = "<group>";
		}};
"""

content = content.replace("/* End PBXGroup section */", new_groups + "/* End PBXGroup section */")

# 4. Add to PBXSourcesBuildPhase
sources_pattern = r'E8FFFE002B000001 /\* Sources \*/ = \{.*?files = \((.*?)\);'
sources_match = re.search(sources_pattern, content, re.DOTALL)

if sources_match:
    files_content = sources_match.group(1)

    new_sources = f"""{files_content}
\t\t\t\tE800000B2B000001 /* ProjectModel.swift in Sources */,
\t\t\t\tE800000D2B000001 /* ProjectsHomeView.swift in Sources */,
\t\t\t\tE800000F2B000001 /* StageSelectionView.swift in Sources */,
\t\t\t\tE80000112B000001 /* CodingWorldGameView.swift in Sources */,"""

    content = content.replace(
        f"files = ({files_content});",
        f"files = ({new_sources}\n\t\t\t);"
    )

# Write the updated project file
with open(project_file, 'w') as f:
    f.write(content)

print("✅ Xcode project updated successfully!")
print("Added files:")
for file in new_files:
    print(f"  - {file['path']}")
