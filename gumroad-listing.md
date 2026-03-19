# Gumroad Listing Copy

## Product Name
Claude Code Safety Kit

## Tagline
The safety net for Claude Code bypass mode. 6 hooks that prevent the worst things from happening.

## Price
$19 (launch: $14 for first 2 weeks)

## Cover Image
Terminal screenshot showing a blocked `git push --force origin main` with the red "BLOCKED" message. Caption: "Your safety net caught that."

---

## Description (paste into Gumroad)

You turned on bypass mode because you wanted speed.

Now Claude runs commands without asking. Most of the time, that's great. Until it force-pushes to main. Or writes your API key into a file that syncs to the cloud. Or a subagent decides `git reset --hard` is the fastest fix.

This kit exists because all of those things almost happened to me.

### What this is

6 hooks that run silently in the background and only show up when they're saving you from disaster. Plus an audit trail, a status line, and a setup wizard.

Not a 135-agent productivity toolkit. Not a skills marketplace. The smallest set of guardrails that prevents the worst things from happening in bypass mode. Nothing more.

### What's unique (not in any other toolkit)

**Credential Guard** -- Scans every Write, Edit, and Bash call for token patterns (GitHub PATs, API keys, Bearer tokens, AWS keys, Slack tokens). Blocks them before they leak into files, commands, or memory. This hook caught my GitHub PAT being written into a memory file that loads into every session.

**Agent Safety Inheritance** -- Subagents don't inherit your safety rules. They're fresh instances with no guardrails. This hook auto-injects your rules into every agent dispatch. They can't go rogue.

**Credential Exfiltration Detection** -- Catches commands that combine a credential pattern with an outbound vector (curl, wget, nc). Not just "is there a token" but "is this command trying to send a token somewhere."

### Everything else included

- Pre-tool blocker: sudo, rm -rf, force push, git reset --hard, DROP DATABASE, bench drop-site, chmod 777, system process kills
- Audit trail: logs every file change and bash command with timestamps, 30-day auto-rotation
- Status line: model, context usage, session time, git branch, active agent -- at a glance
- Project switcher: type "project: myapp" and Claude loads the right repo
- Session context: git state, recent commits, open PRs injected on startup
- Memory examples: 4 types (user, feedback, project, reference) with templates
- CLAUDE.md template: safety rules, context management, communication preferences
- Permission allowlist: pre-approves safe commands so Claude doesn't prompt for ls and git status

### Setup

```
unzip claude-code-safety-kit.zip
cd claude-code-pm-toolkit
./setup-wizard.sh
```

Asks 8 questions. Generates everything. 10 minutes. Run `./validate.sh` to verify hooks actually work.

### Who this is for

Anyone running Claude Code in bypass mode who has ever thought "what if it runs the wrong command."

- PMs and founders shipping with Claude Code daily
- Non-technical users who turned on bypass mode for speed and need guardrails
- Engineers who want a pre-built safety layer without building one from scratch

### FAQ

**How is this different from free toolkits?**
Free toolkits optimize for doing more (135 agents, 400 skills). This optimizes for not destroying things. The credential guard, agent safety inheritance, and exfiltration detection don't exist anywhere else.

**Platforms?** macOS + Linux. Not Windows. CLI only (not Claude Web/Desktop).

**Speed impact?** Under 100ms per hook. Unnoticeable.

**Customizable?** Yes. Shell scripts + Python with inline comments.

**Updates?** Re-download from Gumroad. All future versions included.

---

## Gumroad Settings

- **Type:** Digital product
- **Price:** $14 launch, $19 regular
- **File:** claude-code-safety-kit.zip
- **Refund policy:** 30-day no-questions-asked
- **Tags:** claude code, ai safety, bypass mode, developer tools, guardrails, hooks
- **Categories:** Software, Developer Tools
