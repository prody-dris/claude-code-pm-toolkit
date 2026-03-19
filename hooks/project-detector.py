#!/usr/bin/env python3
"""Project Detector Hook -- UserPromptSubmit

Triggers when the user starts a message with "project:" or "project -".
Automatically switches Claude into the correct project directory,
pulls latest from git, and loads project context.

USAGE:
  Type "project: alpha" in Claude Code and it will:
  1. cd into the Project Alpha directory
  2. Run git pull to get latest changes
  3. Read the CLAUDE.md in that directory for project context
  4. Confirm the switch

HOW TO CUSTOMIZE:
Edit the PROJECT_MAP dictionary below. Each entry maps a shorthand name
(what you type) to the actual folder name in your projects directory.

You can add multiple aliases for the same project. The detector uses
longest-match-first, so more specific aliases take priority.

PROJECTS_DIR should point to your projects parent directory.
Default is ~/Projects -- change it if yours is different.

INPUT FORMAT:
UserPromptSubmit sends JSON with a "prompt" field containing the user's message.
"""

import sys
import json
import os
import re

# ============================================================
# PROJECT MAP -- Customize this with your actual projects
# ============================================================
# Format: "shorthand": "Actual Folder Name"
#
# The shorthand is what you type after "project:".
# The folder name must match exactly (case-sensitive) the directory
# name inside your PROJECTS_DIR.
#
# You can add multiple aliases for the same project.
# ============================================================
PROJECT_MAP = {
    # Example entries -- replace with your own:
    "alpha": "Project Alpha",
    "project alpha": "Project Alpha",
    "beta": "Project Beta",
    "project beta": "Project Beta",
    "website": "Company Website",
    "site": "Company Website",
    "api": "Backend API",
    "backend": "Backend API",
    "mobile": "Mobile App",
    "app": "Mobile App",
    "docs": "Documentation Site",
    # Add your projects here:
    # "shorthand": "Exact Folder Name",
}

# ============================================================
# Projects directory -- where all your project folders live
# Change this if your projects are somewhere other than ~/Projects
# ============================================================
PROJECTS_DIR = os.path.expanduser("~/Projects")

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)

# UserPromptSubmit uses the "prompt" field per the official docs
prompt = data.get("prompt", data.get("content", data.get("message", "")))
if not prompt:
    sys.exit(0)

prompt_stripped = prompt.strip().lower()

# Only trigger if message starts with "project:" or "project -" or "project --"
match = re.match(r'^project[\s]*[:\-]+\s*(.+)', prompt_stripped)
if not match:
    sys.exit(0)

project_query = match.group(1).strip()

# Find matching project (longest match first for specificity)
matched_folder = None
for key in sorted(PROJECT_MAP.keys(), key=len, reverse=True):
    if key in project_query:
        matched_folder = PROJECT_MAP[key]
        break

if matched_folder:
    project_path = os.path.join(PROJECTS_DIR, matched_folder)
    if os.path.isdir(project_path):
        result = {
            "hookSpecificOutput": {
                "hookEventName": "UserPromptSubmit",
                "additionalContext": (
                    f'PROJECT SWITCH: The user explicitly requested to load project "{matched_folder}". '
                    f"Do these steps in order:\n"
                    f'1. cd into "{project_path}" using Bash (quote the path if it has spaces)\n'
                    f"2. Run 'git pull' to get latest from GitHub\n"
                    f"3. Read the CLAUDE.md in that directory to load project context\n"
                    f'4. Confirm to the user: loaded project "{matched_folder}" with latest context\n'
                    f"Do not ask -- just execute silently."
                ),
            }
        }
        print(json.dumps(result))
    else:
        result = {
            "hookSpecificOutput": {
                "hookEventName": "UserPromptSubmit",
                "additionalContext": (
                    f'PROJECT NOT FOUND: Matched project "{matched_folder}" but the directory '
                    f'"{project_path}" does not exist. '
                    f"Tell the user the directory is missing and ask them to check the path."
                ),
            }
        }
        print(json.dumps(result))
else:
    # No match -- list available projects
    available = sorted(set(PROJECT_MAP.values()))
    result = {
        "hookSpecificOutput": {
            "hookEventName": "UserPromptSubmit",
            "additionalContext": (
                f'PROJECT NOT FOUND: The user tried to load project "{project_query}" '
                f"but it didn't match any known project. "
                f"Show them the available projects: {', '.join(available)}"
            ),
        }
    }
    print(json.dumps(result))
