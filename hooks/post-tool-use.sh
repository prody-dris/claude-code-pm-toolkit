#!/bin/bash
# ============================================================
# PostToolUse Audit Hook -- Daily Change Log
# ============================================================
# Runs AFTER every Write, Edit, and Bash tool call.
# Logs what happened to a daily file for review.
#
# Log location: ~/.claude/logs/changes-YYYY-MM-DD.log
# Auto-rotates: deletes logs older than 30 days
#
# Each entry looks like:
#   [14:32:07] Write -> /path/to/file.py
#   [14:32:09] Bash -> git commit -m "fix bug"
#   [14:32:11] Edit -> /path/to/config.json
#
# To change retention, modify the -mtime value in the find
# command at the bottom (e.g., -mtime +90 for 90 days).
# ============================================================

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null)

LOG_DIR="$HOME/.claude/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/changes-$(date +%Y-%m-%d).log"

if [ "$TOOL_NAME" = "Write" ] || [ "$TOOL_NAME" = "Edit" ]; then
  FILE_PATH=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('file_path','unknown'))" 2>/dev/null)
  echo "[$(date '+%H:%M:%S')] $TOOL_NAME -> $FILE_PATH" >> "$LOG_FILE"

elif [ "$TOOL_NAME" = "Bash" ]; then
  COMMAND=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command','unknown'))" 2>/dev/null)
  # Truncate long commands to 200 chars for readability
  COMMAND_SHORT=$(echo "$COMMAND" | head -c 200)
  echo "[$(date '+%H:%M:%S')] Bash -> $COMMAND_SHORT" >> "$LOG_FILE"
fi

# Rotate logs older than 30 days
find "$LOG_DIR" -name "changes-*.log" -mtime +30 -delete 2>/dev/null

exit 0
