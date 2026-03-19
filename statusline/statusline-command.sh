#!/bin/sh
# ============================================================
# Claude Code Status Line -- Compact Co-Pilot Dashboard
# ============================================================
# Shows at-a-glance information in the Claude Code status bar:
# - Model name and context window size
# - Session title (from /tmp/claude-session-title.txt)
# - Context usage with visual progress bar
# - Session duration (time used / time remaining)
# - Lines added/removed (if any)
# - Git branch (cached, refreshes every 5 seconds)
# - Active agent name (if any)
# - Rotating tidbit from tidbits file
#
# The script receives JSON via stdin from Claude Code with:
# - .model.display_name
# - .context_window.context_window_size
# - .context_window.used_percentage
# - .cost.total_lines_added / .cost.total_lines_removed
# - .cost.total_duration_ms
# - .workspace.current_dir
# - .agent.name
#
# Requires: jq (brew install jq)
# ============================================================

input=$(cat)

# ── MODEL (compact: "Opus 4.6·1M") ──────────────────────────
model=$(echo "$input" | jq -r '.model.display_name // "?"')
ctx_size=$(echo "$input" | jq -r '.context_window.context_window_size // 200000')
if [ "$ctx_size" -ge 1000000 ]; then sz="1M"
elif [ "$ctx_size" -ge 200000 ]; then sz="200K"
else sz=$(printf '%dk' $((ctx_size / 1000))); fi
model_fmt="${model}·${sz}"

# ── TITLE (from temp file, set by session-start or user) ─────
title_file="/tmp/claude-session-title.txt"
title=$(cat "$title_file" 2>/dev/null)
[ -z "$title" ] && title="untitled"

# ── CONTEXT (compact bar: "42% ████░░░░░░") ──────────────────
ctx_used=$(echo "$input" | jq -r '.context_window.used_percentage // 0')
ctx_int=$(printf '%.0f' "$ctx_used")

filled=$((ctx_int / 10)); empty=$((10 - filled))
bar=""; i=0; while [ $i -lt $filled ]; do bar="${bar}█"; i=$((i+1)); done
i=0; while [ $i -lt $empty ]; do bar="${bar}░"; i=$((i+1)); done

nudge=""
if [ "$ctx_int" -ge 90 ]; then nudge=" !! compact!"
elif [ "$ctx_int" -ge 70 ]; then nudge=" ->compact"; fi

ctx_fmt="${ctx_int}%${bar}${nudge}"

# ── LINES (compact: "+156 -23" only if > 0) ──────────────────
la=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
lr=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')
lines_fmt=""
if [ "$la" -gt 0 ] || [ "$lr" -gt 0 ]; then
  lines_fmt="+${la}-${lr}"
fi

# ── DURATION (compact: "39m^ 4h21mv") ────────────────────────
# Assumes 5-hour session window. Change ws=18000 if different.
raw_ms=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
ts=$((raw_ms / 1000)); ws=18000

ch=$((ts/3600)); cm=$(((ts%3600)/60))
if [ "$ch" -gt 0 ]; then used="${ch}h${cm}m"; else used="${cm}m"; fi

rs=$((ws - ts)); [ "$rs" -lt 0 ] && rs=0
rh=$((rs/3600)); rm=$(((rs%3600)/60))
if [ "$rs" -le 0 ]; then left="expired !!"
elif [ "$rh" -gt 0 ]; then left="${rh}h${rm}m"
else left="${rm}m"; fi

dur_warn=""
if [ "$rs" -le 1800 ] && [ "$rs" -gt 0 ]; then dur_warn=" !!"; fi

time_fmt="${used}^${left}v${dur_warn}"

# ── GIT (cached, compact: "~main") ───────────────────────────
# Caches git branch for 5 seconds to avoid slowdowns
git_fmt=""
cwd=$(echo "$input" | jq -r '.workspace.current_dir // empty')
if [ -n "$cwd" ]; then
  GC="/tmp/cl-git-cache"; GA=5
  now=$(date +%s)
  mt=0; [ -f "$GC" ] && mt=$(stat -f %m "$GC" 2>/dev/null || echo 0)
  if [ $((now - mt)) -gt $GA ] || [ ! -f "$GC" ]; then
    b=$(git -C "$cwd" branch --show-current 2>/dev/null)
    echo "${b:-}" > "$GC"
  fi
  cb=$(cat "$GC" 2>/dev/null)
  [ -n "$cb" ] && git_fmt="~${cb}"
fi

# ── AGENT (only when active) ─────────────────────────────────
agent=$(echo "$input" | jq -r '.agent.name // empty')
agent_fmt=""
[ -n "$agent" ] && agent_fmt="[${agent}]"

# ── TIDBIT (rotates per minute, shifts weekly) ────────────────
# Reads from ~/.claude/tidbits.txt -- one line per tidbit
tf="$HOME/.claude/tidbits.txt"
tidbit=""
if [ -f "$tf" ]; then
  tl=$(wc -l < "$tf" | tr -d ' ')
  if [ "$tl" -gt 0 ]; then
    mn=$(date +%-M)
    wk=$(date +%-V)
    tidbit=$(sed -n "$(( ((wk * 17 + mn) % tl) + 1 ))p" "$tf")
  fi
fi

# ── ASSEMBLE (tight pipe-separated) ──────────────────────────
out="${model_fmt} | ${title} | ${ctx_fmt} | ${time_fmt}"

[ -n "$lines_fmt" ] && out="${out} | ${lines_fmt}"
[ -n "$git_fmt" ] && out="${out} | ${git_fmt}"
[ -n "$agent_fmt" ] && out="${out} | ${agent_fmt}"
[ -n "$tidbit" ] && out="${out} | ${tidbit}"

printf '%s' "$out"
