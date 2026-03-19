#!/bin/bash
# ============================================================
# Session Start Hook -- Context Injection
# ============================================================
# Runs at the beginning of every Claude Code session.
# Gathers context (date, git state, open PRs) and injects it
# so Claude starts with situational awareness.
#
# Also fires after compaction (SessionStart with source=compact)
# to re-inject critical context that may be lost.
#
# CUSTOMIZATION:
# - Update the "User" line with your name and role
# - Update the "Quick Reminders" section with your preferences
# - Add or remove sections as needed
# ============================================================

# Read stdin to check if this is a compact event
INPUT=$(cat)
SOURCE=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('source','startup'))" 2>/dev/null)

# Reset session title to clean default (only on fresh start, not compact)
if [ "$SOURCE" = "startup" ] || [ "$SOURCE" = "clear" ]; then
  echo "Session -- Name pending" > /tmp/claude-session-title.txt
fi

# Current date and day
DAY=$(date "+%A, %B %d, %Y")
TIME=$(date "+%I:%M %p")

# Check if we're in a git repo and gather context
GIT_INFO=""
if git rev-parse --is-inside-work-tree 2>/dev/null; then
  REPO_NAME=$(basename "$(git rev-parse --toplevel)" 2>/dev/null)
  BRANCH=$(git branch --show-current 2>/dev/null)
  UNCOMMITTED=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  RECENT_COMMITS=$(git log --oneline -3 2>/dev/null)
  OPEN_PRS=""
  if command -v gh &>/dev/null; then
    OPEN_PRS=$(gh pr list --limit 5 --state open 2>/dev/null)
  fi

  GIT_INFO="
## Current Repository
- **Repo:** ${REPO_NAME}
- **Branch:** ${BRANCH}
- **Uncommitted changes:** ${UNCOMMITTED} files

### Recent commits
${RECENT_COMMITS}
"

  if [ -n "$OPEN_PRS" ]; then
    GIT_INFO="${GIT_INFO}
### Open PRs
${OPEN_PRS}
"
  fi
fi

# Output context for Claude
# For compact events, output a shorter reminder
if [ "$SOURCE" = "compact" ]; then
  cat <<EOF
## Post-Compaction Context Refresh
- **Date:** ${DAY}
- **Time:** ${TIME}
- **User:** [YOUR_NAME] -- [YOUR_ROLE] at [YOUR_COMPANY]
${GIT_INFO}
## Safety Reminder (re-injected after compaction)
All safety rules from CLAUDE.md are still in effect. The pre-tool-use hook will block dangerous commands, but do not attempt them. Check the project CLAUDE.md if you need to reload project-specific context.
EOF
else
  cat <<EOF
## Session Context
- **Date:** ${DAY}
- **Time:** ${TIME}
- **User:** [YOUR_NAME] -- [YOUR_ROLE] at [YOUR_COMPANY]
- **Working directory:** $(pwd)
${GIT_INFO}
## Quick Reminders
- [YOUR_NAME] is a non-technical PM. Write all code from scratch. Never ask to make edits manually.
- Check the project CLAUDE.md for project-specific context before starting work.

## Session Title
If the working directory is inside ~/Projects/, auto-set the session title from the folder name. Otherwise, ask: **"What are we working on today?"** Then write the answer (formatted as "Project -- Objective") to \`/tmp/claude-session-title.txt\` so the status line can display it. Example: \`echo "Project Alpha -- Bug Fix for Auth Flow" > /tmp/claude-session-title.txt\`
EOF
fi
