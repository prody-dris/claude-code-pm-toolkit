#!/bin/bash
# ============================================================
# Claude Code PM Toolkit -- Installer
# ============================================================
# Installs the toolkit into ~/.claude/ with proper structure.
# Backs up existing files before overwriting.
# No sudo required. Interactive -- asks before overwriting.
#
# Usage: ./install.sh
# ============================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Target directories
CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"
LOGS_DIR="$CLAUDE_DIR/logs"

# Source directories (relative to this script)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/templates"
HOOKS_SRC_DIR="$SCRIPT_DIR/hooks"
STATUSLINE_DIR="$SCRIPT_DIR/statusline"
TIDBITS_DIR="$SCRIPT_DIR/tidbits"

# Backup directory
BACKUP_DIR="$CLAUDE_DIR/backup-$(date +%Y%m%d-%H%M%S)"

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Claude Code PM Toolkit -- Installer${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""
echo "This will install the toolkit into: $CLAUDE_DIR"
echo ""

# ── Check prerequisites ──────────────────────────────────────

echo -e "${YELLOW}Checking prerequisites...${NC}"

if ! command -v python3 &>/dev/null; then
  echo -e "${RED}ERROR: python3 is required but not found.${NC}"
  echo "Install Python 3: https://www.python.org/downloads/"
  exit 1
fi
echo "  python3 -- found"

if ! command -v jq &>/dev/null; then
  echo -e "${YELLOW}  jq -- not found (required for status line)${NC}"
  echo ""
  read -p "  Install jq via Homebrew? (y/n): " install_jq
  if [ "$install_jq" = "y" ] || [ "$install_jq" = "Y" ]; then
    if command -v brew &>/dev/null; then
      brew install jq
      echo -e "  ${GREEN}jq installed.${NC}"
    else
      echo -e "${RED}  Homebrew not found. Install jq manually: https://jqlang.github.io/jq/download/${NC}"
      echo "  The status line will not work without jq, but everything else will."
    fi
  else
    echo "  Skipping jq. The status line will not work without it."
  fi
else
  echo "  jq -- found"
fi

if ! command -v git &>/dev/null; then
  echo -e "${YELLOW}  git -- not found (some features won't work)${NC}"
else
  echo "  git -- found"
fi

if command -v claude &>/dev/null; then
  echo "  claude -- found"
else
  echo -e "${YELLOW}  claude -- not found (install Claude Code CLI first)${NC}"
fi

echo ""

# ── Create directories ───────────────────────────────────────

echo -e "${YELLOW}Creating directories...${NC}"
mkdir -p "$CLAUDE_DIR"
mkdir -p "$HOOKS_DIR"
mkdir -p "$LOGS_DIR"
echo "  $CLAUDE_DIR -- ready"
echo "  $HOOKS_DIR -- ready"
echo "  $LOGS_DIR -- ready"
echo ""

# ── Backup check ─────────────────────────────────────────────

has_existing=false
existing_files=()

for f in "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.local.json" \
         "$CLAUDE_DIR/session-start.sh" "$CLAUDE_DIR/statusline-command.sh" "$CLAUDE_DIR/tidbits.txt"; do
  if [ -f "$f" ]; then
    has_existing=true
    existing_files+=("$f")
  fi
done

for f in "$HOOKS_DIR/pre-tool-use.sh" "$HOOKS_DIR/post-tool-use.sh" "$HOOKS_DIR/credential-guard.py" \
         "$HOOKS_DIR/agent-safety-gate.py" "$HOOKS_DIR/project-detector.py"; do
  if [ -f "$f" ]; then
    has_existing=true
    existing_files+=("$f")
  fi
done

if [ "$has_existing" = true ]; then
  echo -e "${YELLOW}Existing files detected:${NC}"
  for f in "${existing_files[@]}"; do
    echo "  $(basename "$f")"
  done
  echo ""
  read -p "Back up existing files before overwriting? (y/n): " do_backup
  if [ "$do_backup" = "y" ] || [ "$do_backup" = "Y" ]; then
    mkdir -p "$BACKUP_DIR"
    mkdir -p "$BACKUP_DIR/hooks"
    for f in "${existing_files[@]}"; do
      if [[ "$f" == *"/hooks/"* ]]; then
        cp "$f" "$BACKUP_DIR/hooks/" 2>/dev/null
      else
        cp "$f" "$BACKUP_DIR/" 2>/dev/null
      fi
    done
    echo -e "${GREEN}  Backed up to: $BACKUP_DIR${NC}"
    echo ""
  fi

  read -p "Overwrite existing files with toolkit versions? (y/n): " do_overwrite
  if [ "$do_overwrite" != "y" ] && [ "$do_overwrite" != "Y" ]; then
    echo ""
    echo "Aborting. No files were modified."
    echo "Your backup (if created) is at: $BACKUP_DIR"
    exit 0
  fi
  echo ""
fi

# ── Install templates ────────────────────────────────────────

echo -e "${YELLOW}Installing templates...${NC}"

cp "$TEMPLATES_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
echo "  CLAUDE.md -- installed"

cp "$TEMPLATES_DIR/settings.json" "$CLAUDE_DIR/settings.json"
echo "  settings.json -- installed"

cp "$TEMPLATES_DIR/settings.local.json" "$CLAUDE_DIR/settings.local.json"
echo "  settings.local.json -- installed"

echo ""

# ── Install hooks ─────────────────────────────────────────────

echo -e "${YELLOW}Installing hooks...${NC}"

cp "$HOOKS_SRC_DIR/pre-tool-use.sh" "$HOOKS_DIR/pre-tool-use.sh"
chmod +x "$HOOKS_DIR/pre-tool-use.sh"
echo "  pre-tool-use.sh -- installed (chmod +x)"

cp "$HOOKS_SRC_DIR/post-tool-use.sh" "$HOOKS_DIR/post-tool-use.sh"
chmod +x "$HOOKS_DIR/post-tool-use.sh"
echo "  post-tool-use.sh -- installed (chmod +x)"

cp "$HOOKS_SRC_DIR/credential-guard.py" "$HOOKS_DIR/credential-guard.py"
chmod +x "$HOOKS_DIR/credential-guard.py"
echo "  credential-guard.py -- installed (chmod +x)"

cp "$HOOKS_SRC_DIR/agent-safety-gate.py" "$HOOKS_DIR/agent-safety-gate.py"
chmod +x "$HOOKS_DIR/agent-safety-gate.py"
echo "  agent-safety-gate.py -- installed (chmod +x)"

cp "$HOOKS_SRC_DIR/project-detector.py" "$HOOKS_DIR/project-detector.py"
chmod +x "$HOOKS_DIR/project-detector.py"
echo "  project-detector.py -- installed (chmod +x)"

cp "$HOOKS_SRC_DIR/session-start.sh" "$CLAUDE_DIR/session-start.sh"
chmod +x "$CLAUDE_DIR/session-start.sh"
echo "  session-start.sh -- installed (chmod +x)"

echo ""

# ── Install status line ──────────────────────────────────────

echo -e "${YELLOW}Installing status line...${NC}"

cp "$STATUSLINE_DIR/statusline-command.sh" "$CLAUDE_DIR/statusline-command.sh"
chmod +x "$CLAUDE_DIR/statusline-command.sh"
echo "  statusline-command.sh -- installed (chmod +x)"

echo ""

# ── Install tidbits ──────────────────────────────────────────

echo -e "${YELLOW}Installing tidbits...${NC}"

# Combine all tidbit files into one
cat "$TIDBITS_DIR"/*.txt > "$CLAUDE_DIR/tidbits.txt"
echo "  tidbits.txt -- installed ($(wc -l < "$CLAUDE_DIR/tidbits.txt" | tr -d ' ') lines)"

echo ""

# ── Done ─────────────────────────────────────────────────────

echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  Installation complete.${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "Next steps:"
echo ""
echo "  1. Edit ~/.claude/CLAUDE.md"
echo "     Replace [YOUR_NAME], [YOUR_ROLE], [YOUR_COMPANY], etc."
echo "     with your actual information."
echo ""
echo "  2. Edit ~/.claude/hooks/project-detector.py"
echo "     Update PROJECT_MAP with your project names and folders."
echo ""
echo "  3. Edit ~/.claude/session-start.sh"
echo "     Update the user name and role in the output."
echo ""
echo "  4. Restart Claude Code"
echo "     Your new setup takes effect immediately."
echo ""
echo "  5. (Optional) Copy templates/project-claude-md.md"
echo "     to each of your project directories as CLAUDE.md"
echo "     and fill in project-specific details."
echo ""

if [ -d "$BACKUP_DIR" ]; then
  echo -e "  ${YELLOW}Backup location: $BACKUP_DIR${NC}"
  echo ""
fi

echo "Logs will be written to: $LOGS_DIR"
echo ""
