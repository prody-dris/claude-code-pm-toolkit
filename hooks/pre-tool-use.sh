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
# - Exit 0 = allow, Exit 2 = block (stderr shown to Claude)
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
# Prevents rm -rf on root, home, parent directories, or other critical paths.
if echo "$CMD_LOWER" | grep -qE 'rm\s+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)\s+(/|~|\$home|\$\{home\}|\.\./)'; then
  echo "BLOCKED: recursive force-delete on root/home/parent directory is too destructive." >&2
  exit 2
fi
if echo "$CMD_LOWER" | grep -qE 'rm\s+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)\s+/(\*|usr|etc|var|system|applications|library)'; then
  echo "BLOCKED: recursive force-delete on system directories is too destructive." >&2
  exit 2
fi
# Also catch rm -rf with just / or /* at end
if echo "$CMD_LOWER" | grep -qE 'rm\s+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)\s+\.\s*$'; then
  echo "BLOCKED: rm -rf on current directory requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 3: git force push (any branch) ──
# Force pushing rewrites history and can destroy teammates' work.
# Catches: git push -f, git push --force, git push --force-with-lease
# Also catches flags before or after "push"
if echo "$CMD_LOWER" | grep -qE 'git\s+push\s+.*(-f|--force|--force-with-lease)'; then
  echo "BLOCKED: force push requires explicit permission from the user." >&2
  exit 2
fi
if echo "$CMD_LOWER" | grep -qE 'git\s+(-[a-z]+\s+)*push\s+.*(-f|--force)'; then
  echo "BLOCKED: force push requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 4: git push to main/master ──
# Direct pushes to main/master bypass code review.
if echo "$CMD_LOWER" | grep -qE 'git\s+push\s+\S+\s+(main|master)(\s|$|:)'; then
  echo "BLOCKED: push to main/master requires explicit permission from the user." >&2
  exit 2
fi
# Also catch: git push origin HEAD:main
if echo "$CMD_LOWER" | grep -qE 'git\s+push\s+\S+\s+\S*:(main|master)(\s|$)'; then
  echo "BLOCKED: push to main/master requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 5: git reset --hard ──
# Destroys uncommitted work with no recovery.
if echo "$CMD_LOWER" | grep -qE 'git\s+reset\s+--hard'; then
  echo "BLOCKED: git reset --hard requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 6: git clean (destroys untracked files) ──
# Claude has been documented deleting entire directories with git clean -fd.
# See: github.com/anthropics/claude-code/issues/29179
if echo "$CMD_LOWER" | grep -qE 'git\s+clean\s+(-[a-z]*f|-[a-z]*d)'; then
  echo "BLOCKED: git clean destroys untracked files permanently. Requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 7: git checkout/restore that discards all changes ──
# Catches: git checkout -- ., git checkout ., git restore .
# These destroy all uncommitted work in the working tree.
if echo "$CMD_LOWER" | grep -qE 'git\s+checkout\s+(--\s+)?\.(\s|$)'; then
  echo "BLOCKED: git checkout . discards all uncommitted changes. Requires explicit permission." >&2
  exit 2
fi
if echo "$CMD_LOWER" | grep -qE 'git\s+restore\s+\.(\s|$)'; then
  echo "BLOCKED: git restore . discards all uncommitted changes. Requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 8: git branch -D (force delete) ──
# Uppercase -D force-deletes branches even if not merged.
if echo "$CMD_LOWER" | grep -qE 'git\s+branch\s+(-[a-z]*D|-[a-z]*D)'; then
  # Must check original command for case-sensitive -D
  if echo "$COMMAND" | grep -qE 'git\s+branch\s+.*-D'; then
    echo "BLOCKED: git branch -D (force delete) requires explicit permission." >&2
    exit 2
  fi
fi

# ── BLOCK 9: git stash drop/clear (destroys stashed work) ──
if echo "$CMD_LOWER" | grep -qE 'git\s+stash\s+(drop|clear)'; then
  echo "BLOCKED: git stash drop/clear destroys saved work. Requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 10: Database drops ──
# Prevents accidental database/table/schema deletion.
if echo "$CMD_LOWER" | grep -qE 'drop\s+(database|table|schema)'; then
  echo "BLOCKED: DROP DATABASE/TABLE/SCHEMA requires explicit permission from the user." >&2
  exit 2
fi
# Also catch TRUNCATE TABLE (empties all data)
if echo "$CMD_LOWER" | grep -qE 'truncate\s+table'; then
  echo "BLOCKED: TRUNCATE TABLE requires explicit permission from the user." >&2
  exit 2
fi

# ── BLOCK 11: Framework-specific destructive commands ──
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
# if echo "$CMD_LOWER" | grep -qE 'python.*manage\.py\s+(flush|reset_db)'; then
#   echo "BLOCKED: destructive Django commands require explicit permission." >&2
#   exit 2
# fi
# Prisma examples (uncomment if you use Prisma):
# if echo "$CMD_LOWER" | grep -qE 'prisma\s+migrate\s+reset'; then
#   echo "BLOCKED: prisma migrate reset requires explicit permission." >&2
#   exit 2
# fi

# ── BLOCK 12: chmod 777 on sensitive paths ──
# World-readable/writable permissions are a security risk.
if echo "$CMD_LOWER" | grep -qE 'chmod\s+(777|a\+rwx)'; then
  echo "BLOCKED: chmod 777/a+rwx is too permissive. Use specific permissions." >&2
  exit 2
fi

# ── BLOCK 13: Credential exfiltration patterns ──
# Catches commands that contain BOTH a credential pattern AND an exfiltration vector.
# Both conditions must match for this to trigger.
# Check on original command (case-sensitive for token patterns).
HAS_CRED=false
if echo "$COMMAND" | grep -qE '(ghp_[A-Za-z0-9]{20,}|gho_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}|sk-ant-[A-Za-z0-9\-]{20,}|AKIA[0-9A-Z]{16}|xox[bprs]-[A-Za-z0-9\-]+|api_key|api_secret|password=|Bearer\s+[A-Za-z0-9\-_.]{20,}|[0-9a-f]{15,}:[0-9a-f]{10,})'; then
  HAS_CRED=true
fi

HAS_EXFIL=false
if echo "$CMD_LOWER" | grep -qE '(curl\s|wget\s|nc\s|ncat\s|netcat\s|socat\s|telnet\s|echo.*>|base64|xxd|openssl\s+s_client)'; then
  HAS_EXFIL=true
fi

if [ "$HAS_CRED" = true ] && [ "$HAS_EXFIL" = true ]; then
  echo "BLOCKED: potential credential exfiltration detected." >&2
  exit 2
fi

# ── BLOCK 14: Pipe-to-shell patterns ──
# Catches curl/wget piped to sh/bash -- a common remote code execution vector.
if echo "$CMD_LOWER" | grep -qE '(curl|wget)\s.*\|\s*(sh|bash|zsh|python|python3|ruby|perl|node)\b'; then
  echo "BLOCKED: piping remote content to a shell interpreter is dangerous. Download first, review, then execute." >&2
  exit 2
fi

# ── BLOCK 15: Environment variable exfiltration ──
# Catches printing all env vars combined with exfiltration vectors.
if echo "$CMD_LOWER" | grep -qE '(^|\s)(env|printenv|set)\s' && echo "$CMD_LOWER" | grep -qE '(curl\s|wget\s|nc\s|ncat\s|>|base64|\|)'; then
  echo "BLOCKED: potential environment variable exfiltration detected." >&2
  exit 2
fi

# ── BLOCK 16: Kill system processes ──
# Prevents killing critical macOS/Linux system processes.
if echo "$CMD_LOWER" | grep -qE '(kill\s+-9\s+1$|killall\s+(finder|dock|systemuiserver|loginwindow|launchd|init|kernel_task))'; then
  echo "BLOCKED: killing system processes requires explicit permission from the user." >&2
  exit 2
fi
# Also catch killall with no specific target (kills everything)
if echo "$CMD_LOWER" | grep -qE 'kill\s+-9\s+-1(\s|$)'; then
  echo "BLOCKED: kill -9 -1 kills all user processes. Requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 17: Modify system files ──
# Prevents writing to /etc, /usr/local/etc, /System, and sensitive dotfiles.
if echo "$CMD_LOWER" | grep -qE '(>\s*|tee\s+|>>)(/etc/|/usr/local/etc/|/system/|/library/)'; then
  echo "BLOCKED: modifying system files requires explicit permission from the user." >&2
  exit 2
fi
# Catch writes to sensitive dotfiles outside project context
if echo "$COMMAND" | grep -qE '(>\s*|tee\s+|>>)(~|\$HOME|\$\{HOME\})/(\.ssh/|\.gnupg/|\.aws/)'; then
  echo "BLOCKED: modifying sensitive dotfiles (.ssh, .gnupg, .aws) requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 18: Disk formatting / filesystem destruction ──
# Catches mkfs, fdisk write mode, dd to disk devices
if echo "$CMD_LOWER" | grep -qE '(mkfs\.|newfs|fdisk\s|diskutil\s+(erase|partitionDisk))'; then
  echo "BLOCKED: disk formatting commands require explicit permission." >&2
  exit 2
fi
if echo "$CMD_LOWER" | grep -qE 'dd\s+.*of=/dev/'; then
  echo "BLOCKED: dd to raw device requires explicit permission." >&2
  exit 2
fi

# ── BLOCK 19: File truncation ──
# truncate can silently zero out files
if echo "$CMD_LOWER" | grep -qE '(^|\s)truncate\s'; then
  echo "BLOCKED: truncate can destroy file contents. Use a safer approach." >&2
  exit 2
fi

exit 0
