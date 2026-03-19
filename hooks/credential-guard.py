#!/usr/bin/env python3
"""Credential Guard -- PreToolUse Hook

Scans every Write, Edit, and Bash tool call for credential patterns
and blocks them before they can be written to files, echoed to stdout,
or included in commands.

This prevents:
- API keys being written to memory files or committed to git
- Tokens being included in curl commands visible in logs
- Passwords being echoed or redirected to files
- Credentials leaking into any file that isn't .env or CLAUDE.md

HOW IT WORKS:
1. Claude Code sends JSON to stdin with tool_name and tool_input
2. We extract the content being written/executed
3. We check it against known credential patterns
4. If a match is found, we return a deny decision via JSON
5. Claude sees the denial and must find another approach

TO ADD PATTERNS:
Add regex patterns to the CREDENTIAL_PATTERNS list below.
Each pattern should match a specific credential format.

TO ADD ALLOWED PATHS:
Add filename suffixes to the ALLOWED_PATHS list.
Files matching these paths are exempt from scanning.
"""

import sys
import json
import re

# ============================================================
# Credential patterns to detect
# Add your own patterns here for services you use.
# ============================================================
CREDENTIAL_PATTERNS = [
    r'ghp_[A-Za-z0-9]{36,}',           # GitHub Personal Access Token
    r'gho_[A-Za-z0-9]{36,}',           # GitHub OAuth token
    r'github_pat_[A-Za-z0-9_]{82,}',   # GitHub fine-grained PAT
    r'sk-[A-Za-z0-9]{32,}',            # OpenAI / Anthropic API keys
    r'Bearer\s+[A-Za-z0-9\-_.]{20,}',  # Bearer tokens
    r'api_secret\s*[=:]\s*\S+',        # api_secret assignments
    r'api_key\s*[=:]\s*\S+',           # api_key assignments
    r'password\s*[=:]\s*\S{8,}',       # password assignments (8+ chars)
    r'[0-9a-f]{15,}:[0-9a-f]{10,}',    # API key:secret format (e.g., Frappe)
    r'AKIA[0-9A-Z]{16}',               # AWS Access Key ID
    r'xox[bprs]-[A-Za-z0-9\-]+',       # Slack tokens
    # Add more patterns for your services:
    # r'sk_live_[A-Za-z0-9]{24,}',     # Stripe live secret key
    # r'sq0csp-[A-Za-z0-9\-_]{43}',    # Square access token
    # r'SG\.[A-Za-z0-9\-_]{22}\.[A-Za-z0-9\-_]{43}',  # SendGrid API key
]

# Tools to inspect and which field contains the content
TOOLS_TO_CHECK = {
    'Bash': 'command',
    'Write': 'content',
    'Edit': 'new_string',
}

# ============================================================
# Paths where credentials ARE allowed
# These are the safe places for credentials to live.
# ============================================================
ALLOWED_PATHS = [
    '.env',
    'CLAUDE.md',
    'tests/.env',
    '.env.local',
    '.env.development',
]

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)

tool_name = data.get('tool_name', '')
tool_input = data.get('tool_input', {})

if tool_name not in TOOLS_TO_CHECK:
    sys.exit(0)

# For Write/Edit, check if the target path is in the allowed list
if tool_name in ('Write', 'Edit'):
    file_path = tool_input.get('file_path', '')
    for allowed in ALLOWED_PATHS:
        if file_path.endswith(allowed):
            sys.exit(0)

# Get the content to inspect
field = TOOLS_TO_CHECK[tool_name]
content = tool_input.get(field, '')

if not content:
    sys.exit(0)

# Check for credential patterns
for pattern in CREDENTIAL_PATTERNS:
    match = re.search(pattern, content)
    if match:
        matched_text = match.group(0)
        # Redact for the error message (show first 6 and last 3 chars)
        redacted = matched_text[:6] + '***' + matched_text[-3:] if len(matched_text) > 9 else '***'

        result = {
            "hookSpecificOutput": {
                "hookEventName": "PreToolUse",
                "decision": {
                    "behavior": "deny",
                    "message": (
                        f"CREDENTIAL GUARD: Blocked -- detected credential pattern "
                        f"({redacted}) in {tool_name} call. Credentials must never be "
                        f"written to memory files, echoed, or included in commands. "
                        f"Store them only in project CLAUDE.md or .env files."
                    )
                }
            }
        }
        print(json.dumps(result))
        sys.exit(0)

sys.exit(0)
