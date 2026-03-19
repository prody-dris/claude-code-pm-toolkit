# Gumroad Listing Copy

## Product Name
Claude Code PM Toolkit

## Tagline (short description)
Production-grade safety, audit, and productivity setup for Claude Code. Built for PMs, founders, and non-technical power users.

## Price
$19

## Cover Image Suggestion
Terminal screenshot showing the status line + a blocked destructive command. Caption: "Safety net included."

---

## Description (paste into Gumroad)

### The problem

Claude Code in bypass mode is powerful but dangerous. No guardrails, no audit trail, no memory system. One bad command — a force push, a dropped database, a leaked API key — and you're scrambling.

Most setups are fragile. Yours doesn't have to be.

### What you get

A complete, battle-tested Claude Code configuration built by a Product Manager running enterprise SaaS products daily. Not theory — this is what I actually use.

**Safety hooks (6 files)**
- Pre-tool blocker: stops sudo, rm -rf, force push, database drops, and 8 other destructive patterns before they execute
- Credential guard: scans every Write, Edit, and Bash call for tokens and API keys — blocks them from leaking into files or commands
- Agent safety gate: auto-injects safety rules into every subagent so they can't go rogue
- Audit trail: logs every file change and bash command with 30-day auto-rotation

**Productivity tools**
- Status line: model, session title, context usage bar, time remaining, git branch, active agent — all in one compact line
- Project detector: type "project: my-app" and Claude auto-switches directories, pulls latest, loads context
- Session manager: auto-injects date, git status, recent commits, and open PRs at session start
- Memory system: structured examples for 4 memory types (user, feedback, project, reference)

**Configuration templates**
- Global CLAUDE.md with safety rules, context management, and communication preferences
- Per-project CLAUDE.md template
- Permission allowlist (settings.local.json) with safe defaults
- Hook wiring (settings.json) ready to drop in

**Setup scripts**
- Setup wizard: answer 8 questions, get a fully customized configuration
- Installer: one command, backs up your existing setup first
- Validator: verifies every hook works before you rely on it
- Uninstaller: clean removal with optional backup restore

### What this prevents (real scenarios)

- A subagent running `bench drop-site` on your production server
- API tokens accidentally written into memory files (loaded into every future session)
- Force-pushing over your teammate's work
- `rm -rf /` variants slipping through
- Credentials appearing in bash history or audit logs
- Silent failures with no audit trail

### Who this is for

- Product Managers who use Claude Code daily
- Founders and non-technical team leads in bypass mode
- Anyone who wants Claude Code's power without the anxiety

### What's included

- 26 files across 7 directories
- 6 production-ready hooks (Python + Bash)
- 4 shell scripts (setup wizard, installer, validator, uninstaller)
- 3 configuration templates
- 3 tidbit packs for status line personality
- 5 example memory files
- MIT license — use it, modify it, share it internally

### Quick start

```
unzip claude-code-pm-toolkit.zip
cd claude-code-pm-toolkit
./setup-wizard.sh
```

The wizard asks your name, role, tech stack, and projects — then generates and installs everything. Run `./validate.sh` to confirm it's working.

### FAQ

**Does this work on Linux?**
Yes. macOS and Linux. Not Windows (Claude Code CLI doesn't support Windows natively).

**Does this work with Claude Web or Claude Desktop?**
No. This is specifically for Claude Code CLI (the terminal tool).

**Will this slow down Claude Code?**
No. Hooks add ~50ms per tool call. Unnoticeable.

**Can I customize the safety rules?**
Yes. Everything is in editable shell scripts and Python files. The CLAUDE.md template has inline comments showing what to change.

**How do I get updates?**
Re-download from Gumroad. Your purchase includes all future versions.

---

## Gumroad Settings

- **Type:** Digital product
- **Price:** $19 (consider $14 launch price for first 2 weeks)
- **File:** claude-code-pm-toolkit.zip
- **Refund policy:** 30-day no-questions-asked
- **Tags:** claude code, ai tools, developer tools, productivity, safety
- **Categories:** Software, Developer Tools
