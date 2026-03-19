# Claude Memory Index

# ============================================================
# This file lives at ~/.claude/projects/[project-hash]/memory/MEMORY.md
# Claude uses it to maintain persistent context across sessions.
#
# HOW IT WORKS:
# - Each line references a memory file with a brief description
# - Claude reads this index at session start to know what it remembers
# - Memory files contain detailed context about specific topics
# - Claude creates new memory files as it learns about you
#
# CATEGORIES OF MEMORY:
# - user_role.md     -- Who you are, your background, your level
# - feedback_*.md    -- Corrections you've given (how Claude should adapt)
# - project_*.md     -- Project-specific context and state
# - reference_*.md   -- Tools, repos, integrations, credentials locations
#
# IMPORTANT: Never put credentials in memory files.
# The credential-guard.py hook will block it, but just don't try.
# Memory files should say "credentials in project CLAUDE.md" not the actual values.
# ============================================================

- [user_role.md](user_role.md) -- Role, background, technical level, working preferences
- [feedback_example.md](feedback_example.md) -- Feedback on code style and communication
- [project_example.md](project_example.md) -- Project Alpha context, repos, current state
- [reference_example.md](reference_example.md) -- Tools, integrations, GitHub repos, key references
