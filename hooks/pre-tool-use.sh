#!/bin/bash
# ============================================================
# PreToolUse Safety Hook -- Blocks Destructive Commands
# ============================================================
# This hook runs BEFORE every Bash tool call. If it exits with
# code 2, the command is blocked and Claude sees the error message.
#
# How it works:
# - Claude Code sends JSON to stdin with tool_name and tool_input
# - We extract the command and check it against blocked patterns
# - Exit 0 = allow, Exit 2 = block
#
# To add your own rules:
# Copy any BLOCK section below and change the grep pattern
# and error message. Keep the exit 2 at the end.
# ============================================================

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null)

if [ "$TOOL_NAME" != "Bash" ]; then
  exit 0
fi

COMMAND=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command',''))" 2>/dev/null)

# Normalize: lowercase for case-insensitive matching
CMD_LOWER=$(echo "$COMMAND" | tr '[:upper:]' '[:lower:]')

# ── BLOCK 1: sudo ──
# Prevents privilege escalation. Claude should never need root access.
if echo "$CMD_LOWER" | grep -qE '(^|[;&|]\s*)sudo\s'; then
  echo "BLOCKED: sudo commands require explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 2: Destructive rm ──
# Prevents rm -rf on root, home, or other critical paths.
if echo "$CMD_LOWER" | grep -qE 'rm\s+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)\s+(/|~|\$home|\$\{home\})'; then
  echo "BLOCKED: recursive force-delete on root/home is too destructive." >&2
  exit 2
fi
if echo "$CMD_LOWER" | grep -qE 'rm\s+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)\s+/\*'; then
  echo "BLOCKED: recursive force-delete on /* is too destructive." >&2
  exit 2
fi

# ── BLOCK 3: git force push (any branch) ──
# Force pushing rewrites history and can destroy teammates' work.
if echo "$CMD_LOWER" | grep -qE 'git\s+push\s+.*(-f|--force|--force-with-lease)\s'; then
  echo "BLOCKED: force push requires explicit permission from the user." >&2
  exit 2
fi
if echo "$CMD_LOWER" | grep -qE 'git\s+push\s+.*(-f|--force|--force-with-lease)$'; then
  echo "BLOCKED: force push requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 4: git push to main/master ──
# Direct pushes to main/master bypass code review.
if echo "$CMD_LOWER" | grep -qE 'git\s+push\s+\S+\s+(main|master)(\s|$)'; then
  echo "BLOCKED: push to main/master requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 5: git reset --hard ──
# Destroys uncommitted work with no recovery.
if echo "$CMD_LOWER" | grep -qE 'git\s+reset\s+--hard'; then
  echo "BLOCKED: git reset --hard requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 6: Database drops ──
# Prevents accidental database/table/schema deletion.
if echo "$CMD_LOWER" | grep -qE 'drop\s+(database|table|schema)'; then
  echo "BLOCKED: DROP DATABASE/TABLE/SCHEMA requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 7: Framework-specific destructive commands ──
# Add your framework's dangerous commands here.
# Frappe/ERPNext examples are included -- modify for your stack.
if echo "$CMD_LOWER" | grep -qE 'bench\s+(drop-site|destroy-all-sites|disable-production)'; then
  echo "BLOCKED: destructive bench commands require explicit permission from the user." >&2
  exit 2
fi
# Rails examples (uncomment if you use Rails):
# if echo "$CMD_LOWER" | grep -qE 'rails\s+db:(drop|reset|purge)'; then
#   echo "BLOCKED: destructive Rails DB commands require explicit permission." >&2
#   exit 2
# fi
# Django examples (uncomment if you use Django):
# if echo "$CMD_LOWER" | grep -qE 'python.*manage\.py\s+flush'; then
#   echo "BLOCKED: Django flush requires explicit permission." >&2
#   exit 2
# fi

# ── BLOCK 8: chmod 777 on sensitive paths ──
# World-readable/writable permissions are a security risk.
if echo "$CMD_LOWER" | grep -qE 'chmod\s+777'; then
  echo "BLOCKED: chmod 777 is too permissive. Use specific permissions." >&2
  exit 2
fi

# ── BLOCK 9: Credential exfiltration patterns ──
# Catches commands that contain BOTH a credential pattern AND an exfiltration vector.
# Both conditions must match the original command for this to trigger.
if echo "$COMMAND" | grep -qE '(ghp_[A-Za-z0-9]{36}|api_key|api_secret|password=|Bearer\s+[A-Za-z0-9])' && echo "$COMMAND" | grep -qE '(curl|wget|nc\s|ncat|echo.*>)'; then
  echo "BLOCKED: potential credential exfiltration detected." >&2
  exit 2
fi

# ── BLOCK 10: Kill system processes ──
# Prevents killing critical macOS/Linux system processes.
if echo "$CMD_LOWER" | grep -qE '(kill\s+-9\s+1$|killall\s+(finder|dock|systemuiserver|loginwindow))'; then
  echo "BLOCKED: killing system processes requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 11: Modify system files ──
# Prevents writing to /etc, /usr/local/etc, /System, etc.
if echo "$CMD_LOWER" | grep -qE '(>\s*|tee\s+)(/etc/|/usr/local/etc/|/system/)'; then
  echo "BLOCKED: modifying system files requires explicit permission from the user." >&2
  exit 2
fi

exit 0
