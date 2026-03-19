# Claude Code Safety Kit

**The safety net for Claude Code bypass mode.**

You turned on bypass mode because you wanted speed. Now Claude runs commands without asking. Most of the time, that's great. Until it force-pushes to main. Or writes your API key into a file that syncs to the cloud. Or a subagent decides `git reset --hard` is the fastest fix.

This kit exists because all of those things almost happened to me.

I'm a Product Manager, not an engineer. I run Claude Code in bypass mode every day to manage enterprise SaaS products. I needed guardrails that work silently in the background and only show up when they're saving me from disaster.

There are plenty of Claude Code toolkits on GitHub with 135+ agents and 400,000 skills. This isn't that. **This is the smallest set of hooks that prevents the worst things from happening.** Nothing more.

---

## What makes this different

Every other Claude Code toolkit optimizes for **doing more**. This one optimizes for **not destroying things**.

Three hooks that don't exist anywhere else:

**1. Credential Guard** (`credential-guard.py`)
A pre-tool hook that scans every Write, Edit, and Bash call for credential patterns -- GitHub PATs, API keys, Bearer tokens, AWS keys, Slack tokens -- and hard-blocks them before they land in files, commands, or memory. Other toolkits tell you "don't commit .env files." This one catches the token your AI wrote into a markdown file three directories deep.

**2. Agent Safety Inheritance** (`agent-safety-gate.py`)
When you spawn subagents, they don't inherit your safety rules. They're fresh instances with no guardrails. This hook auto-injects your safety rules into every agent dispatch -- subagents, background agents, worktree agents. They can't go rogue because they literally receive your rules before they start.

**3. Credential Exfiltration Detection** (in `pre-tool-use.sh`)
Catches commands that combine a credential pattern with an outbound vector (curl, wget, nc). Not just "is there a token in this command" but "is this command trying to send a token somewhere."

On top of those, the standard safety hooks: blocks for sudo, rm -rf, force push, git reset --hard, DROP DATABASE, bench drop-site, chmod 777, system process kills, and system file modification.

---

## The origin story

I was running Claude Code in bypass mode on a client's enterprise SaaS project. During a routine session, I asked Claude to "remember the GitHub setup for next time." It helpfully wrote my GitHub PAT, UAT API token, and staging API token into a memory file -- in plaintext.

That memory file loads into every conversation. Every session. Every agent.

I caught it during a manual audit. That's when I built the credential guard. Then the agent safety gate. Then the rest.

Every hook in this kit exists because something almost went wrong.

---

## What's inside

### Safety layer (the reason you're buying this)

| Hook | What it blocks |
|------|---------------|
| `pre-tool-use.sh` | sudo, rm -rf variants, force push, push to main/master, git reset --hard, DROP DATABASE/TABLE/SCHEMA, bench drop-site/destroy, chmod 777, credential exfiltration, system process kills, system file modification |
| `credential-guard.py` | GitHub PATs, OAuth tokens, fine-grained PATs, OpenAI/Anthropic keys, Bearer tokens, API key/secret assignments, Frappe tokens, AWS access keys, Slack tokens -- in any Write, Edit, or Bash call |
| `agent-safety-gate.py` | Subagents running without safety rules. Auto-injects your guardrails into every agent dispatch. |
| `post-tool-use.sh` | Silent failures. Logs every Write, Edit, and Bash command with timestamps. 30-day auto-rotation. |

### Productivity layer (the bonus)

| Tool | What it does |
|------|-------------|
| `session-start.sh` | Injects date, git state, recent commits, open PRs into session context on startup. Resets session title to prevent stale titles from previous sessions. |
| `project-detector.py` | Type "project: myapp" and Claude auto-switches directories, pulls latest, loads CLAUDE.md. |
| `statusline-command.sh` | Compact status bar: model, session title, context usage bar, time used/remaining, git branch, active agent, rotating tidbits. |
| `tidbits/` | Three packs of status bar personality: AI safety, productivity, engineering wisdom. |

### Configuration templates

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Global instructions template with safety rules, context management, and communication preferences. All placeholders marked with `[YOUR_NAME]` etc. |
| `project-claude-md.md` | Per-project template for individual repos. |
| `settings.json` | Hook wiring -- connects all hooks to the right lifecycle events. |
| `settings.local.json` | Permission allowlist -- pre-approves safe commands (ls, git status, etc.) so Claude doesn't prompt for every harmless action. |

### Setup scripts

| Script | What it does |
|--------|-------------|
| `setup-wizard.sh` | Asks your name, role, tech stack, projects. Generates fully customized config files. Runs installer. |
| `install.sh` | Copies files to `~/.claude/`, backs up existing config first, sets permissions. |
| `validate.sh` | Verifies all files exist, hooks parse correctly, JSON is valid, safety hooks actually block test commands. |
| `uninstall.sh` | Clean removal with optional backup restore. Keeps your CLAUDE.md and memory if you want. |

---

## What this prevents (real scenarios)

These are things that actually happened or almost happened during real bypass-mode sessions:

- **Token in memory file**: Asked Claude to "remember the GitHub setup." It wrote the PAT into a memory file loaded into every future session. Credential guard now blocks this.
- **Force push to main**: Claude "cleaned up" git history with `git push --force origin main`. Pre-tool hook blocks all force pushes.
- **Subagent drops database**: Dispatched a subagent to fix a bug. It decided `bench drop-site` was faster than debugging. Agent safety gate now injects rules that forbid this.
- **API key in curl**: Claude constructed a curl command with a Bearer token visible in the command and audit log. Credential guard catches it.
- **rm -rf with variable expansion**: Claude tried `rm -rf $HOME/old-project` but the variable was empty. Pre-tool hook blocks rm -rf on home directory paths.
- **chmod 777 on config**: Claude made a config file world-readable to "fix a permissions issue." Blocked.
- **No audit trail**: Something went wrong in a session but there was no record of what commands ran. Post-tool hook now logs everything.

---

## Setup

### Prerequisites

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) installed and authenticated
- Python 3.8+
- Git
- `jq` (`brew install jq` on macOS, `apt install jq` on Linux)

### Recommended: Setup Wizard

```bash
unzip claude-code-safety-kit.zip
cd claude-code-pm-toolkit
./setup-wizard.sh
```

Asks 8 plain-English questions. Generates customized config. Installs everything. Takes about 10 minutes.

### Manual Install

```bash
./install.sh
```

Then edit three files to customize: `~/.claude/CLAUDE.md` (replace placeholders), `~/.claude/hooks/project-detector.py` (add your projects), `~/.claude/session-start.sh` (your name/role).

### Verify

```bash
./validate.sh
```

Checks file existence, permissions, syntax, JSON validity, and runs behavioral tests on the safety hooks.

### Uninstall

```bash
./uninstall.sh
```

---

## FAQ

**How is this different from the free Claude Code toolkits on GitHub?**
Those toolkits give you 135 agents, 400 skills, and 150 plugins. They optimize for doing more. This kit gives you 6 hooks that prevent the worst things from happening. The credential guard, agent safety inheritance, and exfiltration detection don't exist in any other toolkit. If you want more capabilities, use those. If you want to not destroy your production server, use this.

**Does this work on Linux?**
Yes. macOS and Linux. Not Windows.

**Does this work with Claude Web or Claude Desktop?**
No. Claude Code CLI only. Uses hooks, settings.json, and status line -- CLI-specific features.

**Will this slow down Claude Code?**
No. Each hook runs in under 100ms.

**Can I customize the safety rules?**
Yes. All hooks are editable shell scripts and Python files with inline comments.

**What if I already have a CLAUDE.md and hooks?**
The installer backs up your existing `~/.claude/` config before overwriting. You can restore anytime with `./uninstall.sh`.

**How do I get updates?**
Re-download from Gumroad. Purchase includes all future versions.

---

## Troubleshooting

**Hooks aren't blocking anything**
Run `./validate.sh`. Check that `~/.claude/settings.json` has the hook configuration and all hooks are executable (`chmod +x ~/.claude/hooks/*`).

**"python3 not found"**
Install Python 3: `brew install python3` (macOS) or `sudo apt install python3` (Linux).

**validate.sh shows failures**
Re-run `./install.sh` to restore original hooks, then re-apply customizations.

**Status line is blank**
Install jq: `brew install jq`. The status line needs it to parse JSON.

**Project detector doesn't find my project**
Check `~/.claude/hooks/project-detector.py` -- folder names in `PROJECT_MAP` must exactly match directory names (case-sensitive).

---

## Built by

A Product Manager who runs Claude Code in bypass mode on enterprise SaaS products every day. Not an engineer showing off a config -- a PM who needed to stop Claude from destroying things and built the minimum viable safety net to make bypass mode sustainable.

Every hook exists because of a near-miss. Nothing here is theoretical.

---

MIT License. See [LICENSE](LICENSE).
