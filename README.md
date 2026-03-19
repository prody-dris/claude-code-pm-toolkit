# Claude Code PM Toolkit

**Production-grade safety and configuration for non-technical Claude Code power users.**

Most Claude Code setups are fragile -- no safety net, no audit trail, no memory. One bad command and your production database is gone. One careless agent and your API keys are in a commit message. This toolkit fixes that.

Built and battle-tested by a Product Manager running enterprise SaaS products with Claude Code in bypass mode every day. Every hook, every rule, every guard exists because something almost went wrong.

---

## Who This Is For

- **Product Managers** who use Claude Code to ship features without writing code
- **Founders** running their startup's codebase through Claude with bypass mode
- **Non-technical team leads** who need Claude Code guardrails without slowing down
- **Anyone** who wants Claude Code in bypass mode with a safety net, not a prayer

If you run Claude Code in bypass mode and have ever thought "what if it runs the wrong command," this is for you.

---

## What's Inside

### Safety Hooks (the core value)

| Hook | What it does |
|------|-------------|
| `pre-tool-use.sh` | Blocks destructive bash commands before they execute: sudo, force push, git reset --hard, DROP DATABASE, rm -rf /, chmod 777, system process kills, credential exfiltration |
| `credential-guard.py` | Scans every Write, Edit, and Bash call for credential patterns (GitHub PATs, API keys, Bearer tokens, AWS keys, Slack tokens) and blocks them before they leak |
| `agent-safety-gate.py` | Automatically injects safety rules into every subagent, worktree agent, and background agent -- they inherit your guardrails without you remembering to add them |
| `post-tool-use.sh` | Logs every file change and bash command to a daily audit trail with timestamps. 30-day auto-rotation. |
| `project-detector.py` | Type "project: alpha" and Claude auto-switches to that repo, pulls latest, loads project context |
| `session-start.sh` | Gathers git state, recent commits, open PRs, and injects session context on startup |

### Templates

| Template | Purpose |
|----------|---------|
| `CLAUDE.md` | Global instructions template -- tells Claude who you are, how to work with you, and what it must never do |
| `settings.json` | Hook wiring -- connects all hooks to the right lifecycle events |
| `settings.local.json` | Permission allowlist -- pre-approves safe commands so Claude doesn't ask permission for `ls` and `git status` |
| `project-claude-md.md` | Per-project CLAUDE.md template for individual repos |

### Status Line

A compact, information-dense status bar showing: model name, session title, context usage with visual bar, session duration, git branch, active agent, and rotating wisdom tidbits.

### Memory System

Example memory index and memory files showing how to build persistent context that survives across sessions -- role context, project details, tool references, and feedback patterns.

---

## What This Prevents

Real scenarios this toolkit guards against:

- **Token in memory file**: You ask Claude to "remember the GitHub setup" and it writes your PAT into a memory file that syncs to the cloud. The credential guard blocks this.
- **Force push to main**: Claude decides to clean up git history and runs `git push --force origin main`. The pre-tool hook blocks this.
- **sudo rm -rf**: Claude tries to clean up a directory and goes nuclear. Blocked.
- **Agent goes rogue**: You dispatch a subagent to fix a bug and it decides to `git reset --hard` without asking. The agent safety gate injects guardrails into every agent automatically.
- **chmod 777 on secrets**: Claude makes a config file world-readable. Blocked.
- **DROP DATABASE in a migration**: Claude writes raw SQL with DROP TABLE. Blocked before execution.
- **API key in curl command**: Claude constructs a curl with your Bearer token visible in the audit log. The credential guard catches it.
- **Credential exfiltration**: A command tries to pipe credentials to curl or wget. The pre-tool hook detects the combination and blocks it.

---

## What You Get

- **Safety without friction**: Hooks run silently in the background. You only notice them when they save you.
- **Full audit trail**: Every file write, edit, and bash command logged with timestamps. Review what Claude did in any session.
- **Persistent memory**: Claude remembers your role, your projects, your preferences, and your feedback across sessions.
- **Project switching**: Say "project: alpha" and Claude loads the right repo, pulls latest, reads context. No manual cd and context-loading.
- **Agent inheritance**: Spawn as many subagents as you want -- they all inherit your safety rules automatically.
- **Status awareness**: Always know your context usage, session time remaining, current branch, and active agent at a glance.
- **Credential isolation**: Credentials stay in .env files and project CLAUDE.md files. They never leak into memory, commits, or commands.

---

## Quick Setup

### Prerequisites

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) installed and authenticated
- Python 3.8+ (comes with macOS)
- Git
- `jq` (install with `brew install jq` if needed)

### Option A: Setup Wizard (recommended)

The setup wizard asks you a series of questions and generates a fully customized configuration automatically. No manual placeholder editing required.

```bash
cd claude-code-pm-toolkit
./setup-wizard.sh
```

It will:
1. Ask your name, role, company, tech stack, tools, and project directories
2. Generate a customized `~/.claude/CLAUDE.md` with all placeholders filled in
3. Generate a customized `project-detector.py` with your actual projects mapped
4. Generate a customized `session-start.sh` with your identity
5. Run `install.sh` to copy the remaining files (hooks, status line, settings)

### Option B: Manual Install

```bash
cd claude-code-pm-toolkit
./install.sh
```

The installer will:
1. Back up your existing `~/.claude/` config files (if any)
2. Copy templates to `~/.claude/`
3. Copy hooks to `~/.claude/hooks/`
4. Set correct permissions (chmod +x on all hooks)
5. Create the logs directory

Then manually edit:
1. `~/.claude/CLAUDE.md` -- Replace all `[PLACEHOLDERS]` with your actual info
2. `~/.claude/hooks/project-detector.py` -- Update `PROJECT_MAP` with your projects
3. `~/.claude/session-start.sh` -- Update the user name and role

### Verify Installation

```bash
./validate.sh
```

The validator checks all files exist, permissions are correct, hooks parse without errors, JSON configs are valid, and the safety hooks actually block dangerous commands. It prints a pass/fail summary.

### Uninstall

```bash
./uninstall.sh
```

The uninstaller can restore from a backup or selectively remove toolkit files while keeping your personal CLAUDE.md and memory files.

---

## Customization Guide

### Adding Your Own Safety Rules

Edit `hooks/pre-tool-use.sh` and add new BLOCK sections following the pattern:

```bash
# -- BLOCK N: Description --
if echo "$CMD_LOWER" | grep -qE 'your_pattern_here'; then
  echo "BLOCKED: explanation." >&2
  exit 2
fi
```

### Adding Credential Patterns

Edit `hooks/credential-guard.py` and add patterns to the `CREDENTIAL_PATTERNS` list:

```python
r'your_regex_pattern_here',  # Description
```

### Adding Projects

Edit `hooks/project-detector.py` and add entries to `PROJECT_MAP`:

```python
"shortname": "Actual Folder Name",
```

### Customizing the Status Line

Edit `statusline/statusline-command.sh`. The script receives JSON via stdin with model info, context window stats, cost data, and workspace info. Rearrange or add sections as needed.

### Adding Tidbits

Add lines to any file in `tidbits/`. One line per tidbit. The status line rotates through them per minute.

---

## File Reference

```
claude-code-pm-toolkit/
  install.sh                       # Installer
  setup-wizard.sh                  # Interactive setup (recommended)
  validate.sh                      # Post-install verification
  uninstall.sh                     # Clean removal with backup restore
  templates/
    CLAUDE.md                      # Global instructions template
    settings.json                  # Hook wiring
    settings.local.json            # Permission allowlist
    project-claude-md.md           # Per-project template
  hooks/
    pre-tool-use.sh                # Destructive command blocker
    post-tool-use.sh               # Audit trail logger
    credential-guard.py            # Credential leak prevention
    agent-safety-gate.py           # Agent safety inheritance
    project-detector.py            # Project switching
    session-start.sh               # Session startup context
  statusline/
    statusline-command.sh          # Status bar script
  tidbits/
    ai-safety.txt                  # Status bar tidbits
    productivity.txt
    engineering.txt
  examples/
    memory-index.md                # Example memory system
    example-memories/              # Sample memory files

~/.claude/ (after install)
  CLAUDE.md                        # Your customized global instructions
  settings.json                    # Hook wiring
  settings.local.json              # Permission rules
  statusline-command.sh            # Status bar
  session-start.sh                 # Session startup
  tidbits.txt                      # Combined tidbits
  hooks/
    pre-tool-use.sh                # Destructive command blocker
    post-tool-use.sh               # Audit trail logger
    credential-guard.py            # Credential leak prevention
    agent-safety-gate.py           # Agent safety inheritance
    project-detector.py            # Project switching
  logs/
    changes-YYYY-MM-DD.log         # Daily audit logs (auto-created)
```

---

## FAQ

**What platforms are supported?**
macOS and Linux. Windows is not supported (Claude Code CLI is macOS/Linux only).

**Does this work with Claude on the web (claude.ai)?**
No. This toolkit is for [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) only. It uses CLI-specific features (hooks, settings.json, status line) that don't exist in the web interface.

**How do I uninstall?**
Run `./uninstall.sh`. It will optionally restore from a backup created during install, or selectively remove toolkit files while keeping your personal CLAUDE.md and memory files.

**Will this slow down Claude Code?**
No. Each hook runs in under 100ms. You won't notice them unless they block a dangerous command.

**Do I need to be technical to use this?**
No. The setup wizard asks plain-English questions and generates everything for you. If you can run a terminal command, you can use this toolkit.

---

## Troubleshooting

**Hooks aren't running / Claude ignores the safety rules**
- Check that `~/.claude/settings.json` exists and has the correct hook configuration. Run `./validate.sh` to verify.
- Make sure all hooks are executable: `chmod +x ~/.claude/hooks/*`

**"python3 not found" error during install**
- Install Python 3: `brew install python3` (macOS) or `sudo apt install python3` (Linux).
- The credential guard, agent safety gate, and project detector all require Python 3.

**validate.sh shows "syntax errors" in a hook**
- The hook file may have been corrupted during editing. Re-run `./install.sh` to restore the original version, then re-apply your customizations.

**"jq not found" and status line is blank**
- Install jq: `brew install jq` (macOS) or `sudo apt install jq` (Linux).
- The status line requires jq to parse JSON. Everything else works without it.

**Project detector doesn't recognize my project**
- Check `~/.claude/hooks/project-detector.py` and make sure the folder name in `PROJECT_MAP` exactly matches the directory name (case-sensitive).
- Make sure the `PROJECTS_DIR` path is correct.

---

## Built By

This toolkit is built and maintained by a Group Product Manager who uses Claude Code every day to manage enterprise B2B SaaS products. Every hook exists because of a near-miss. Every rule is battle-tested across real production codebases.

The safety rules aren't theoretical -- they come from running Claude Code in bypass mode (maximum speed, maximum risk) and building the guardrails to make that sustainable.

If you're a PM, founder, or non-technical user who wants to use Claude Code seriously without the anxiety of "what if it runs the wrong command," this is your starting point.

---

## License

MIT License. See [LICENSE](LICENSE) for details.
