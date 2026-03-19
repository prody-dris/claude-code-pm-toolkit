#!/usr/bin/env python3
"""Agent Safety Gate -- PreToolUse on Agent

Automatically injects safety rules into every agent dispatch.
This ensures that subagents, worktree agents, and background agents
all inherit the same guardrails as the main Claude instance.

WHY THIS EXISTS:
When you dispatch a subagent (e.g., "use the qa-tester agent to check
this feature"), that agent runs independently. Without this hook, it
has NO knowledge of your safety rules. It could force push, drop a
database, or leak credentials -- because nobody told it not to.

This hook intercepts every Agent tool call and injects a safety context
block that the subagent sees as mandatory instructions.

HOW IT WORKS:
1. Claude Code sends JSON to stdin when the Agent tool is called
2. We check that it's an Agent tool call
3. We return additionalContext with the safety rules
4. The subagent sees these rules as part of its instructions

CUSTOMIZATION:
Edit the SAFETY_CONTEXT string below to match your global safety rules.
Keep it concise -- this gets injected into every agent's context window.
"""

import sys
import json

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)

tool_name = data.get("tool_name", "")
if tool_name != "Agent":
    sys.exit(0)

# ============================================================
# Safety rules injected into every subagent
# Customize this to match YOUR CLAUDE.md safety rules.
# Keep it short -- this consumes agent context window.
# ============================================================
SAFETY_CONTEXT = """INHERITED SAFETY RULES (from global CLAUDE.md -- MANDATORY):
You are a subagent. These rules are non-negotiable:
- NEVER run sudo, rm -rf, git push --force, git reset --hard
- NEVER push to main/master branches
- NEVER drop databases or tables
- NEVER send emails or messages to external/client channels
- NEVER access financial systems or payment gateways
- NEVER share credentials, tokens, API keys, or .env contents
- NEVER delete files outside the current project directory
- NEVER run destructive commands on production
- NEVER modify production server configurations
If ANY of these actions are needed, STOP immediately and return to the main instance with a message explaining what you need permission for. You cannot approve your own dangerous actions."""

result = {
    "hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "additionalContext": SAFETY_CONTEXT
    }
}
print(json.dumps(result))
