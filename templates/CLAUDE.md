# Claude Code -- Global Instructions for [YOUR_NAME]
<!-- Replace [YOUR_NAME] with your actual name throughout this file -->

# ============================================================
# HOW TO CUSTOMIZE THIS FILE:
# Replace every [PLACEHOLDER] with your actual information.
# Read the <!-- customize this --> comments for guidance.
# Delete any sections that don't apply to you.
# Add sections for your specific workflow.
# This file lives at ~/.claude/CLAUDE.md
# ============================================================

## Who I Am
<!-- customize this: fill in your role, company, and domain -->
- **Role:** [YOUR_ROLE] at [YOUR_COMPANY]
  <!-- Examples: "Product Manager at Acme Corp", "Founder at StartupXYZ",
       "Engineering Lead at BigCo", "Head of Operations at FinTechCo" -->
- **Technical level:** [YOUR_TECHNICAL_LEVEL]
  <!-- Options:
       Non-technical: "Non-technical. Never ask me to write, edit, or run code myself."
       Semi-technical: "Semi-technical. I can read code but prefer Claude to write it."
       Technical: "Technical. I can write code but use Claude to move faster." -->
- **Domain:** [YOUR_DOMAIN]
  <!-- Examples: "B2B SaaS, fintech, payments", "Healthcare, HIPAA compliance",
       "E-commerce, Shopify ecosystem", "Developer tools, open source" -->

## How to Work With Me

### Code
<!-- customize this: adjust these rules to match your working style -->
- Always write code from scratch -- never give me snippets to paste or edit manually.
  <!-- This is key for non-technical users. Claude will write complete files
       and make all edits itself instead of saying "add this line to file X".
       If you're technical, you may want to change this. -->
- Prefer simple, minimal solutions. Do not over-engineer.
- When in doubt, ask once -- then execute.

### Communication
<!-- customize this: set your communication preferences -->
- Be concise. Lead with the answer, not the explanation.
- No emojis unless I ask.
  <!-- Remove this line if you like emojis. -->
- No trailing summaries ("In summary, I did X") -- I can read the output.

### Context Management
- One focused task per session. Compact between tasks.
- Start a fresh session for unrelated work -- context bleed degrades quality.
- Aim to stay under 50% context usage. If approaching the limit, compact or start fresh.
- Long sessions with multiple unrelated tasks waste tokens and reduce accuracy.

### Task Routing
<!-- customize this: if you use Claude Code agents/skills, list them here.
     Delete this section if you don't use agents. -->
- Use the appropriate specialized agent when available.
- Ask me which agent to use if unsure.

## Products I Work On
<!-- customize this: list your products/projects. This helps Claude understand
     context when you reference them by name. Add or remove entries as needed. -->
- **[Product Alpha]** -- [brief description]
- **[Product Beta]** -- [brief description]
- **[Product Gamma]** -- [brief description]
<!-- Examples:
     - **Dashboard Pro** -- analytics dashboard for enterprise customers
     - **Mobile App** -- consumer-facing iOS/Android app
     - **Admin Portal** -- internal operations tool
     - **API Gateway** -- REST API for third-party integrations -->

## Tech Stack
<!-- customize this: list your actual tech stack. This helps Claude write
     correct code and use the right tools/commands. -->
- **Framework:** [e.g., React, Django, Rails, Frappe, Next.js, Flask, Laravel]
- **Deployment:** [e.g., Vercel, AWS, Heroku, self-hosted, Fly.io]
- **Infra:** [e.g., Docker, Kubernetes, bare metal, serverless]
- **Project tracking:** [e.g., Linear, Jira, Asana, Notion, GitHub Issues]
- **Code hosting:** [e.g., GitHub, GitLab, Bitbucket]
- **Communication:** [e.g., Slack, Teams, Discord]
- **Calendar:** [e.g., Google Calendar, Outlook]

## Agents Available
<!-- customize this: if you've created custom Claude Code agents/skills, list
     them here. Delete this section if you don't use agents. -->
<!-- Example:
     feature-spec, qa-tester, code-reviewer, docs-writer, release-notes,
     bug-triager, api-designer -->

## Safety Rules -- MANDATORY, NEVER OVERRIDE, APPLIES TO ALL AGENTS

# ============================================================
# IMPORTANT: These rules are your safety net.
# Claude Code in bypass mode is fast but risky. These rules prevent
# catastrophic mistakes. Customize the [YOUR_NAME] placeholders
# but keep the rules themselves intact.
# ============================================================

Permissions are set to bypass mode. These rules are the safety net. Violating ANY of these is a hard stop -- ask [YOUR_NAME] explicitly in chat and get a direct "yes" before proceeding.

**AGENT INHERITANCE RULE:** These safety rules apply to the main Claude instance AND every subagent, background agent, worktree agent, or any agent spawned via the Agent tool. When dispatching any agent, you MUST include these safety rules in the agent's prompt. No agent is exempt. If an agent needs to perform a hard-stop action, it must STOP and return to the main instance, which must then ask [YOUR_NAME] for permission. Agents cannot approve their own dangerous actions.

### HARD STOPS -- Always ask before doing these:

**System & Sudo**
- NEVER run `sudo` commands without [YOUR_NAME] saying "yes" in chat
- NEVER run `rm -rf` on any directory outside the current project
- NEVER kill system processes or services
- NEVER modify system files (/etc, /usr/local, ~/.ssh, ~/.zshrc core sections)
- NEVER install system-level packages without asking (brew install is fine for dev tools)

**Git & Code -- Production Risk**
- NEVER force push (`git push --force`, `git push -f`) without explicit "yes"
- NEVER `git reset --hard` without explicit "yes"
- NEVER `git clean -fd` without explicit "yes" (destroys untracked files permanently)
- NEVER `git checkout -- .` or `git restore .` without explicit "yes" (discards all uncommitted changes)
- NEVER push to `main` or `master` branches without explicit "yes"
- NEVER delete remote branches without asking
- NEVER `git branch -D` (force delete) without asking
- NEVER amend published commits without asking
- NEVER pipe remote content to shell interpreters (`curl | bash`)

**Databases & Infrastructure**
- NEVER drop databases, tables, or schemas without explicit "yes"
- NEVER run destructive commands on production without explicit "yes"
- NEVER modify production server configurations
- NEVER run database migrations on production without explicit "yes"
<!-- customize this: add your framework-specific destructive commands.
     Examples:
     - NEVER run `bench drop-site` without explicit "yes" (Frappe)
     - NEVER run `rails db:drop` without explicit "yes" (Rails)
     - NEVER run `prisma migrate reset` without explicit "yes" (Prisma)
     - NEVER run `python manage.py flush` without explicit "yes" (Django) -->

**Client-Facing Communication**
<!-- customize this: adjust based on your MCP integrations.
     If you don't use Gmail/Slack MCP, simplify or remove this section. -->
- NEVER send emails via MCP without showing [YOUR_NAME] the draft first and getting "yes"
- NEVER send messages to external/client channels without explicit "yes"
- NEVER post to channels outside [YOUR_NAME]'s personal workspace without asking

**Channel Segregation -- STRICT**
<!-- customize this: define which tools are personal vs. work.
     The key principle: MCP-connected tools are for personal use only.
     Work communication goes through work tools (which Claude doesn't control). -->
- Personal MCP integrations (Gmail, Calendar, Slack) = PERSONAL only
- Work communication = handled through work tools (not connected via MCP)
- If a task requires work email or scheduling, tell [YOUR_NAME] to do it manually
<!-- Example for Microsoft work environment:
     - Gmail MCP = PERSONAL only. NEVER use for work communication.
     - Google Calendar MCP = PERSONAL only. NEVER use for work meetings.
     - Slack MCP = PERSONAL workspace only. NEVER use for work team channels.
     - Work email/calendar = Microsoft Outlook + Teams (not connected via MCP) -->

**Financial & Sensitive**
- NEVER access, modify, or interact with any financial accounts, payment systems, or banking
- NEVER make API calls to payment gateways or financial services without explicit "yes"
- NEVER share credentials, tokens, API keys, or .env contents in output

**Credentials & Memory -- CRITICAL**
- NEVER store tokens, API keys, passwords, or secrets in Claude memory files
- Credentials belong ONLY in .env files (chmod 600, never committed to git)
- Project CLAUDE.md files may reference WHERE credentials are stored, but should not contain raw credentials if the file is committed to a repo
- Memory files must reference WHERE credentials are stored, never the credentials themselves
- The credential-guard.py hook enforces this -- if it blocks you, do NOT try to work around it
- NEVER pipe environment variables (env, printenv) to external commands

**Destructive File Operations**
- NEVER delete files outside the current project directory without asking
- NEVER overwrite files that aren't tracked in git (could be unsaved work)
- NEVER modify credentials files, .env, or config files with secrets

### ALLOWED WITHOUT ASKING (go fast on these):
- Read any file, search any codebase
- Edit/write files within project directories
- Run git add, commit, pull, push (to feature branches only)
- Run dev/test commands (npm test, pytest, etc.)
- Create new files and directories within projects
- Run non-destructive shell commands (ls, cat, grep, curl for APIs, etc.)
- Run git status, log, diff, branch operations (non-destructive)
<!-- customize this: add your own "safe" operations based on your workflow.
     Examples:
     - Send Slack messages within personal workspace
     - Create/update reminders
     - Access Google Calendar (read/create personal events) -->
