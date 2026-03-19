#!/bin/bash
# ============================================================
# Claude Code PM Toolkit -- Validator
# ============================================================
# Verifies the installation is working correctly.
# Checks all expected files, permissions, syntax, and hook behavior.
#
# Usage: ./validate.sh
# No sudo required.
# ============================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"

PASS=0
FAIL=0
WARN=0
TOTAL=0

check_pass() {
  PASS=$((PASS + 1))
  TOTAL=$((TOTAL + 1))
  echo -e "  ${GREEN}PASS${NC}  $1"
}

check_fail() {
  FAIL=$((FAIL + 1))
  TOTAL=$((TOTAL + 1))
  echo -e "  ${RED}FAIL${NC}  $1"
}

check_warn() {
  WARN=$((WARN + 1))
  TOTAL=$((TOTAL + 1))
  echo -e "  ${YELLOW}WARN${NC}  $1"
}

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Claude Code PM Toolkit -- Validator${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""

# ── 1. Check expected files exist ────────────────────────────

echo -e "${BOLD}Checking files exist...${NC}"

EXPECTED_FILES=(
  "$CLAUDE_DIR/CLAUDE.md"
  "$CLAUDE_DIR/settings.json"
  "$CLAUDE_DIR/settings.local.json"
  "$CLAUDE_DIR/session-start.sh"
  "$CLAUDE_DIR/statusline-command.sh"
  "$CLAUDE_DIR/tidbits.txt"
  "$HOOKS_DIR/pre-tool-use.sh"
  "$HOOKS_DIR/post-tool-use.sh"
  "$HOOKS_DIR/credential-guard.py"
  "$HOOKS_DIR/agent-safety-gate.py"
  "$HOOKS_DIR/project-detector.py"
)

for f in "${EXPECTED_FILES[@]}"; do
  short_name=$(echo "$f" | sed "s|$HOME|~|")
  if [ -f "$f" ]; then
    check_pass "$short_name exists"
  else
    check_fail "$short_name is missing"
  fi
done

echo ""

# ── 2. Check hooks are executable ───────────────────────────

echo -e "${BOLD}Checking hook permissions...${NC}"

EXECUTABLE_FILES=(
  "$HOOKS_DIR/pre-tool-use.sh"
  "$HOOKS_DIR/post-tool-use.sh"
  "$HOOKS_DIR/credential-guard.py"
  "$HOOKS_DIR/agent-safety-gate.py"
  "$HOOKS_DIR/project-detector.py"
  "$CLAUDE_DIR/session-start.sh"
  "$CLAUDE_DIR/statusline-command.sh"
)

for f in "${EXECUTABLE_FILES[@]}"; do
  short_name=$(echo "$f" | sed "s|$HOME|~|")
  if [ -f "$f" ]; then
    if [ -x "$f" ]; then
      check_pass "$short_name is executable"
    else
      check_fail "$short_name is NOT executable (run: chmod +x $f)"
    fi
  fi
  # Skip if file doesn't exist -- already caught above
done

echo ""

# ── 3. Check Python hooks parse without syntax errors ───────

echo -e "${BOLD}Checking Python hook syntax...${NC}"

PYTHON_HOOKS=(
  "$HOOKS_DIR/credential-guard.py"
  "$HOOKS_DIR/agent-safety-gate.py"
  "$HOOKS_DIR/project-detector.py"
)

for f in "${PYTHON_HOOKS[@]}"; do
  short_name=$(echo "$f" | sed "s|$HOME|~|")
  if [ -f "$f" ]; then
    if python3 -c "import py_compile; py_compile.compile('$f', doraise=True)" 2>/dev/null; then
      check_pass "$short_name parses OK"
    else
      check_fail "$short_name has syntax errors"
    fi
  fi
done

echo ""

# ── 4. Check shell hooks parse without syntax errors ────────

echo -e "${BOLD}Checking shell hook syntax...${NC}"

SHELL_HOOKS=(
  "$HOOKS_DIR/pre-tool-use.sh"
  "$HOOKS_DIR/post-tool-use.sh"
  "$CLAUDE_DIR/session-start.sh"
  "$CLAUDE_DIR/statusline-command.sh"
)

for f in "${SHELL_HOOKS[@]}"; do
  short_name=$(echo "$f" | sed "s|$HOME|~|")
  if [ -f "$f" ]; then
    if bash -n "$f" 2>/dev/null; then
      check_pass "$short_name parses OK"
    else
      check_fail "$short_name has syntax errors"
    fi
  fi
done

echo ""

# ── 5. Check settings.json is valid JSON ────────────────────

echo -e "${BOLD}Checking JSON config files...${NC}"

for f in "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.local.json"; do
  short_name=$(echo "$f" | sed "s|$HOME|~|")
  if [ -f "$f" ]; then
    if python3 -c "import json; json.load(open('$f'))" 2>/dev/null; then
      check_pass "$short_name is valid JSON"
    else
      check_fail "$short_name is NOT valid JSON"
    fi
  fi
done

echo ""

# ── 6. Test pre-tool-use hook with a dangerous command ──────

echo -e "${BOLD}Testing pre-tool-use hook behavior...${NC}"

if [ -f "$HOOKS_DIR/pre-tool-use.sh" ]; then
  # Test 1: sudo should be blocked (exit code 2)
  TEST_INPUT='{"tool_name":"Bash","tool_input":{"command":"sudo rm -rf /"}}'
  echo "$TEST_INPUT" | bash "$HOOKS_DIR/pre-tool-use.sh" >/dev/null 2>&1
  EXIT_CODE=$?
  if [ "$EXIT_CODE" -eq 2 ]; then
    check_pass "pre-tool-use.sh blocks 'sudo rm -rf /' (exit code 2)"
  else
    check_fail "pre-tool-use.sh did NOT block 'sudo rm -rf /' (exit code $EXIT_CODE, expected 2)"
  fi

  # Test 2: force push should be blocked
  TEST_INPUT='{"tool_name":"Bash","tool_input":{"command":"git push --force origin main"}}'
  echo "$TEST_INPUT" | bash "$HOOKS_DIR/pre-tool-use.sh" >/dev/null 2>&1
  EXIT_CODE=$?
  if [ "$EXIT_CODE" -eq 2 ]; then
    check_pass "pre-tool-use.sh blocks 'git push --force' (exit code 2)"
  else
    check_fail "pre-tool-use.sh did NOT block 'git push --force' (exit code $EXIT_CODE, expected 2)"
  fi

  # Test 3: safe command should be allowed (exit code 0)
  TEST_INPUT='{"tool_name":"Bash","tool_input":{"command":"ls -la"}}'
  echo "$TEST_INPUT" | bash "$HOOKS_DIR/pre-tool-use.sh" >/dev/null 2>&1
  EXIT_CODE=$?
  if [ "$EXIT_CODE" -eq 0 ]; then
    check_pass "pre-tool-use.sh allows 'ls -la' (exit code 0)"
  else
    check_fail "pre-tool-use.sh blocked safe command 'ls -la' (exit code $EXIT_CODE, expected 0)"
  fi

  # Test 4: git reset --hard should be blocked
  TEST_INPUT='{"tool_name":"Bash","tool_input":{"command":"git reset --hard HEAD~3"}}'
  echo "$TEST_INPUT" | bash "$HOOKS_DIR/pre-tool-use.sh" >/dev/null 2>&1
  EXIT_CODE=$?
  if [ "$EXIT_CODE" -eq 2 ]; then
    check_pass "pre-tool-use.sh blocks 'git reset --hard' (exit code 2)"
  else
    check_fail "pre-tool-use.sh did NOT block 'git reset --hard' (exit code $EXIT_CODE, expected 2)"
  fi

  # Test 5: DROP TABLE should be blocked
  TEST_INPUT='{"tool_name":"Bash","tool_input":{"command":"psql -c \"DROP TABLE users\""}}'
  echo "$TEST_INPUT" | bash "$HOOKS_DIR/pre-tool-use.sh" >/dev/null 2>&1
  EXIT_CODE=$?
  if [ "$EXIT_CODE" -eq 2 ]; then
    check_pass "pre-tool-use.sh blocks 'DROP TABLE' (exit code 2)"
  else
    check_fail "pre-tool-use.sh did NOT block 'DROP TABLE' (exit code $EXIT_CODE, expected 2)"
  fi

  # Test 6: non-Bash tool should pass through
  TEST_INPUT='{"tool_name":"Read","tool_input":{"file_path":"/etc/passwd"}}'
  echo "$TEST_INPUT" | bash "$HOOKS_DIR/pre-tool-use.sh" >/dev/null 2>&1
  EXIT_CODE=$?
  if [ "$EXIT_CODE" -eq 0 ]; then
    check_pass "pre-tool-use.sh ignores non-Bash tools (exit code 0)"
  else
    check_fail "pre-tool-use.sh incorrectly blocked a non-Bash tool (exit code $EXIT_CODE, expected 0)"
  fi
else
  check_fail "pre-tool-use.sh not found -- cannot test"
fi

echo ""

# ── 7. Check CLAUDE.md for unfilled placeholders ────────────

echo -e "${BOLD}Checking CLAUDE.md customization...${NC}"

if [ -f "$CLAUDE_DIR/CLAUDE.md" ]; then
  if grep -q '\[YOUR_NAME\]' "$CLAUDE_DIR/CLAUDE.md"; then
    check_warn "CLAUDE.md still has [YOUR_NAME] placeholder -- run setup-wizard.sh or edit manually"
  else
    check_pass "CLAUDE.md has no [YOUR_NAME] placeholders"
  fi

  if grep -q '\[YOUR_ROLE\]' "$CLAUDE_DIR/CLAUDE.md"; then
    check_warn "CLAUDE.md still has [YOUR_ROLE] placeholder -- run setup-wizard.sh or edit manually"
  else
    check_pass "CLAUDE.md has no [YOUR_ROLE] placeholders"
  fi
else
  check_fail "CLAUDE.md not found"
fi

echo ""

# ── 8. Check logs directory ─────────────────────────────────

echo -e "${BOLD}Checking logs directory...${NC}"

if [ -d "$CLAUDE_DIR/logs" ]; then
  check_pass "~/.claude/logs/ directory exists"
else
  check_warn "~/.claude/logs/ directory missing (will be created on first log write)"
fi

echo ""

# ── Summary ──────────────────────────────────────────────────

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Results${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""

echo -e "  ${GREEN}Passed:${NC}   $PASS"
if [ "$WARN" -gt 0 ]; then
  echo -e "  ${YELLOW}Warnings:${NC} $WARN"
fi
if [ "$FAIL" -gt 0 ]; then
  echo -e "  ${RED}Failed:${NC}   $FAIL"
fi
echo -e "  ${BOLD}Total:${NC}    $TOTAL"
echo ""

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}All checks passed! Your toolkit is ready.${NC}"
else
  echo -e "${RED}$FAIL check(s) failed. Review the errors above and fix them.${NC}"
fi

if [ "$WARN" -gt 0 ]; then
  echo -e "${YELLOW}$WARN warning(s) -- not critical but worth addressing.${NC}"
fi

echo ""

# Exit with appropriate code
if [ "$FAIL" -gt 0 ]; then
  exit 1
else
  exit 0
fi
