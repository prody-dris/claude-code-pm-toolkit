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
A pre-tool hook that scans every Write, Edit, and Bash call for credential patterns -- GitHub PATs, API keys, Bearer tokens, AWS keys, Slack tokens, private keys, service account files -- and hard-blocks them before they land in files, commands, or memory. Uses the correct `permissionDecision: "deny"` JSON format so Claude understands exactly why it was blocked and adjusts its approach. Other toolkits tell you "don't commit .env files." This one catches the token your AI wrote into a markdown file three directories deep.

**2. Agent Safety Inheritance** (`agent-safety-gate.py`)
When you spawn subagents, they don't inherit your safety rules. They're fresh instances with no guardrails. This hook auto-injects your safety rules into every Agent and Task dispatch -- subagents, background agents, worktree agents. They can't go rogue because they literally receive your rules before they start.

**3. Credential Exfiltration Detection** (in `pre-tool-use.sh`)
Catches commands that combine a credential pattern with an outbound vector (curl, wget, nc, base64). Not just "is there a token in this command" but "is this command trying to send a token somewhere." Also blocks pipe-to-shell patterns (`curl | bash`) that are a common remote code execution vector.

On top of those, the standard safety hooks: blocks for sudo, rm -rf, force push, push to main/master, git reset --hard, git clean -fd, git checkout/restore (bulk discard), git branch -D, git stash drop/clear, DROP DATABASE/TABLE, TRUNCATE TABLE, bench drop-site, chmod 777, disk formatting, file truncation, system process kills, and system file modification.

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
| `pre-tool-use.sh` | sudo, rm -rf variants, force push, push to main/master (including HEAD:main), git reset --hard, git clean -fd, git checkout/restore . (bulk discard), git branch -D (force delete), git stash drop/clear, DROP DATABASE/TABLE/SCHEMA, TRUNCATE TABLE, bench drop-site/destroy, chmod 777, credential exfiltration (curl+token, wget+token, env+pipe), curl pipe to bash, environment variable exfiltration, system process kills, system file modification, sensitive dotfile writes (.ssh, .gnupg, .aws), disk formatting (mkfs, dd to device), file truncation |
| `credential-guard.py` | GitHub PATs (ghp\_, gho\_, ghs\_, ghr\_, github\_pat\_), OpenAI keys, Anthropic keys, Bearer tokens, API key/secret assignments, password assignments, Frappe tokens, AWS access keys (AKIA, ASIA), Slack tokens, RSA/SSH private keys, Google Cloud service account keys, Stripe live/restricted keys, SendGrid keys, Twilio keys -- in any Write, Edit, or Bash call |
| `agent-safety-gate.py` | Subagents (Agent and Task tools) running without safety rules. Auto-injects your guardrails into every dispatch. |
| `post-tool-use.sh` | Silent failures. Logs every Write, Edit, and Bash command with timestamps. 30-day auto-rotation (runs once per day, not every call). |

### Defense in depth

The safety kit uses three layers of protection:

1. **Hook-level blocks** (`pre-tool-use.sh`) -- catches destructive commands via pattern matching (exit code 2)
2. **Credential scanning** (`credential-guard.py`) -- catches credential patterns via JSON deny response
3. **Permission deny rules** (`settings.local.json`) -- backup deny list that Claude Code enforces even if hooks fail

All three must fail for a dangerous command to get through.

### Productivity layer (the bonus)

| Tool | What it does |
|------|-------------|
| `session-start.sh` | Injects date, git state, recent commits, open PRs into session context on startup. Re-injects safety context after compaction. Resets session title to prevent stale titles from previous sessions. |
| `project-detector.py` | Type "project: myapp" and Claude auto-switches directories, pulls latest, loads CLAUDE.md. |
| `statusline-command.sh` | Compact status bar: model, session title, context usage bar, time used/remaining, git branch, active agent, rotating tidbits. |
| `tidbits/` | Three packs of status bar personality: AI safety, productivity, engineering wisdom. |

### Configuration templates

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Global instructions template with safety rules, context management, and communication preferences. All placeholders marked with `[YOUR_NAME]` etc. |
| `project-claude-md.md` | Per-project template for individual repos. |
| `settings.json` | Hook wiring -- connects all hooks to the right lifecycle events with correct matchers. Includes SessionStart matcher for compact events. |
| `settings.local.json` | Permission allowlist for safe commands AND deny rules as backup defense layer. |

### Setup scripts

| Script | What it does |
|--------|-------------|
| `setup-wizard.sh` | Asks your name, role, tech stack, projects. Generates fully customized config files. Runs installer. |
| `install.sh` | Copies files to `~/.claude/`, backs up existing config first, sets permissions. |
| `validate.sh` | Verifies all files exist, hooks parse correctly, JSON is valid. Tests every safety hook with real inputs -- blocked commands, allowed commands, credential detection, agent gate injection. |
| `uninstall.sh` | Clean removal with optional backup restore. Keeps your CLAUDE.md and memory if you want. |

---

## What this prevents (real scenarios)

These are things that actually happened or almost happened during real bypass-mode sessions:

- **Token in memory file**: Asked Claude to "remember the GitHub setup." It wrote the PAT into a memory file loaded into every future session. Credential guard now blocks this.
- **Force push to main**: Claude "cleaned up" git history with `git push --force origin main`. Pre-tool hook blocks all force pushes.
- **Subagent drops database**: Dispatched a subagent to fix a bug. It decided `bench drop-site` was faster than debugging. Agent safety gate now injects rules that forbid this.
- **API key in curl**: Claude constructed a curl command with a Bearer token visible in the command and audit log. Credential guard catches it.
- **rm -rf with variable expansion**: Claude tried `rm -rf $HOME/old-project` but the variable was empty. Pre-tool hook blocks rm -rf on home directory paths.
- **git clean deleted untracked files**: Claude ran `git clean -fd` during a branch switch and permanently deleted untracked work files. Pre-tool hook now blocks all git clean variants. ([Real issue: anthropics/claude-code#29179](https://github.com/anthropics/claude-code/issues/29179))
- **git checkout discarded all changes**: Claude ran `git checkout -- .` to "reset a file" and wiped all uncommitted work. Now blocked.
- **chmod 777 on config**: Claude made a config file world-readable to "fix a permissions issue." Blocked.
- **curl piped to bash**: Claude tried to install a tool with `curl | bash`. Blocked -- download first, review, then execute.
- **Private key in file**: Claude tried to write an SSH private key into a config file. Credential guard catches private key headers.
- **No audit trail**: Something went wrong in a session but there was no record of what commands ran. Post-tool hook now logs everything.

---

## Setup

### Prerequisites

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) installed and authenticated
- Python 3.8+ (`python3 --version` to check)
- Git
- `jq` (optional, for status line -- `brew install jq` on macOS, `apt install jq` on Linux)

### Recommended: Setup Wizard

```bash
unzip claude-code-safety-kit.zip
cd claude-code-pm-toolkit
chmod +x setup-wizard.sh install.sh validate.sh uninstall.sh
./setup-wizard.sh
```

Asks 8 plain-English questions. Generates customized config. Installs everything. Takes about 10 minutes.

### Manual Install

```bash
chmod +x install.sh validate.sh
./install.sh
```

Then edit three files to customize:
1. `~/.claude/CLAUDE.md` -- replace `[YOUR_NAME]`, `[YOUR_ROLE]`, `[YOUR_COMPANY]`, etc.
2. `~/.claude/hooks/project-detector.py` -- update `PROJECT_MAP` with your project names and folders
3. `~/.claude/session-start.sh` -- update the user name and role in the output

### Verify

```bash
./validate.sh
```

Checks file existence, permissions, syntax, JSON validity. Runs behavioral tests on every safety hook -- tests blocked commands, allowed commands, credential detection, and agent safety gate injection. Shows PASS/FAIL for each test.

**Expected output for a healthy installation:**

```
  PASS  blocks 'sudo rm -rf /' (exit 2)
  PASS  blocks 'git push --force' (exit 2)
  PASS  blocks 'git clean -fd' (exit 2)
  PASS  blocks 'git checkout .' (exit 2)
  PASS  blocks 'curl pipe to bash' (exit 2)
  PASS  allows 'ls -la' (exit 0)
  PASS  allows 'git push origin feature' (exit 0)
  PASS  credential-guard blocks GitHub PAT in Write (JSON deny)
  PASS  credential-guard blocks private keys
  PASS  agent-safety-gate injects rules for Agent tool
  PASS  agent-safety-gate injects rules for Task tool
```

### Uninstall

```bash
./uninstall.sh
```

---

## How the hooks work (technical details)

### Hook lifecycle

```
User types command
    |
    v
[PreToolUse] credential-guard.py  --> scans for credentials (JSON deny)
    |
    v
[PreToolUse] pre-tool-use.sh      --> pattern-matches dangerous commands (exit 2)
    |
    v
[PreToolUse] agent-safety-gate.py --> injects rules into Agent/Task dispatches
    |
    v
  Tool executes (if not blocked)
    |
    v
[PostToolUse] post-tool-use.sh    --> logs what happened to daily file
```

### Exit code semantics

| Exit code | Effect |
|-----------|--------|
| 0 | Allow the action. If JSON is on stdout, it is processed (deny/additionalContext). |
| 2 | Block the action. Stderr message is shown to Claude as feedback. JSON on stdout is IGNORED. |
| Other | Allow the action (non-blocking error). Stderr shown in verbose mode only. |

### JSON output formats (per official Claude Code docs)

**PreToolUse (credential-guard.py):**
```json
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Explanation shown to Claude"
  }
}
```

**PreToolUse (agent-safety-gate.py):**
```json
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "additionalContext": "Safety rules injected into agent context"
  }
}
```

**UserPromptSubmit (project-detector.py):**
```json
{
  "hookSpecificOutput": {
    "hookEventName": "UserPromptSubmit",
    "additionalContext": "Project switch instructions"
  }
}
```

### Settings file structure

**`settings.json`** -- Hook wiring with matchers:
- `PreToolUse` on `Bash|Write|Edit` -- credential guard
- `PreToolUse` on `Bash` -- destructive command blocker
- `PreToolUse` on `Agent|Task` -- agent safety gate
- `PostToolUse` on `Write|Edit|Bash` -- audit logger
- `SessionStart` on `startup|resume|clear|compact` -- context injection (including post-compaction)
- `UserPromptSubmit` -- project detector

**`settings.local.json`** -- Permission rules:
- `allow` list for safe commands (ls, git status, npm test, etc.)
- `deny` list as backup defense (sudo, rm -rf, git push --force, etc.)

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
Yes. All hooks are editable shell scripts and Python files with inline comments. Each blocked pattern is a separate section you can modify, add to, or comment out.

**What if I already have a CLAUDE.md and hooks?**
The installer backs up your existing `~/.claude/` config before overwriting. You can restore anytime with `./uninstall.sh`.

**What if a hook has a bug or false positive?**
The validate.sh script tests every hook with real inputs. If a safe command gets blocked, check the grep pattern in `pre-tool-use.sh` -- each block is labeled and independent. You can comment out any block without affecting the others.

**How do I get updates?**
Re-download from Gumroad. Purchase includes all future versions.

**Are the hooks compatible with Claude Code's latest hook format?**
Yes. All hooks use the official JSON output format documented at [code.claude.com/docs/en/hooks](https://code.claude.com/docs/en/hooks): `permissionDecision` for PreToolUse deny/allow decisions, `additionalContext` for context injection, and exit code 2 for simple blocking. Tested against Claude Code as of March 2026.

---

## Troubleshooting

**Hooks aren't blocking anything**
Run `./validate.sh`. If tests pass but hooks don't fire in Claude Code:
1. Check that `~/.claude/settings.json` has the hook configuration (not just `settings.local.json`)
2. Check all hooks are executable: `chmod +x ~/.claude/hooks/*`
3. Open Claude Code and type `/hooks` to verify hooks appear in the menu
4. Toggle verbose mode with `Ctrl+O` to see hook output in the transcript

**"python3 not found"**
Install Python 3: `brew install python3` (macOS) or `sudo apt install python3` (Linux).

**validate.sh shows failures**
Re-run `./install.sh` to restore original hooks, then re-apply customizations.

**Credential guard blocks something that isn't a credential**
The `password\s*[=:]\s*\S{8,}` pattern can match non-credential assignments. Edit `credential-guard.py` and adjust or remove specific patterns in `CREDENTIAL_PATTERNS`. Each pattern has a description comment.

**A safe git command gets blocked**
Check `pre-tool-use.sh` -- each block is labeled (BLOCK 1, BLOCK 2, etc.) and independent. Comment out the specific block that's too aggressive for your workflow.

**Status line is blank**
Install jq: `brew install jq`. The status line needs it to parse JSON.

**Project detector doesn't find my project**
Check `~/.claude/hooks/project-detector.py` -- folder names in `PROJECT_MAP` must exactly match directory names (case-sensitive).

**Hooks work but Claude still runs a dangerous command**
This can happen if:
1. The hook script has a syntax error (check with `bash -n ~/.claude/hooks/pre-tool-use.sh`)
2. Python3 failed silently (check with `echo '{}' | python3 ~/.claude/hooks/credential-guard.py; echo $?`)
3. The settings.json matcher doesn't cover the tool name
4. Claude is using a different tool than expected (e.g., `Write` instead of `Bash`)

**JSON parsing errors in hook output**
If your `~/.zshrc` or `~/.bashrc` has unconditional `echo` statements, they pollute hook stdout. Wrap them in an interactive-shell check:
```bash
# In ~/.zshrc or ~/.bashrc
if [[ $- == *i* ]]; then
  echo "Shell ready"
fi
```

---

## Security notes

- Hooks run locally on your machine. No data is sent to external servers.
- The credential guard uses regex pattern matching, not AI -- it's deterministic and auditable.
- Hooks are the last line of defense in bypass mode. They cannot be bypassed by Claude.
- The `settings.local.json` deny rules are a backup -- even if hooks fail, Claude Code's permission system will block denied commands.
- All hook scripts are MIT-licensed and readable. Audit them yourself before installing.

For more on Claude Code security, see the [official security docs](https://code.claude.com/docs/en/security).

---

## Built by

A Product Manager who runs Claude Code in bypass mode on enterprise SaaS products every day. Not an engineer showing off a config -- a PM who needed to stop Claude from destroying things and built the minimum viable safety net to make bypass mode sustainable.

Every hook exists because of a near-miss. Nothing here is theoretical.

---

MIT License. See [LICENSE](LICENSE).
