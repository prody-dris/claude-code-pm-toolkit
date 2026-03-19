#!/bin/bash
# ============================================================
# Claude Code PM Toolkit -- Uninstaller
# ============================================================
# Removes toolkit files from ~/.claude/ with options to
# restore from backup or keep personal files.
#
# Usage: ./uninstall.sh
# No sudo required. Interactive.
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Claude Code PM Toolkit -- Uninstaller${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""

# ── Check if toolkit is installed ────────────────────────────

if [ ! -d "$HOOKS_DIR" ] && [ ! -f "$CLAUDE_DIR/settings.json" ]; then
  echo "No toolkit installation detected at $CLAUDE_DIR"
  echo "Nothing to uninstall."
  exit 0
fi

# ── Check for backups ────────────────────────────────────────

BACKUP_DIRS=()
for d in "$CLAUDE_DIR"/backup-*/; do
  if [ -d "$d" ]; then
    BACKUP_DIRS+=("$d")
  fi
done

if [ ${#BACKUP_DIRS[@]} -gt 0 ]; then
  echo -e "${GREEN}Backups found:${NC}"
  for i in "${!BACKUP_DIRS[@]}"; do
    backup_name=$(basename "${BACKUP_DIRS[$i]}")
    echo "  $((i + 1))) $backup_name"
  done
  echo ""
  printf "Restore from a backup? (enter number, or 'n' to skip) [n]: "
  read -r restore_choice

  if [ "$restore_choice" != "n" ] && [ "$restore_choice" != "N" ] && [ -n "$restore_choice" ]; then
    idx=$((restore_choice - 1))
    if [ "$idx" -ge 0 ] 2>/dev/null && [ "$idx" -lt "${#BACKUP_DIRS[@]}" ] 2>/dev/null; then
      RESTORE_DIR="${BACKUP_DIRS[$idx]}"
      echo ""
      echo -e "${YELLOW}Restoring from: $(basename "$RESTORE_DIR")${NC}"

      # Remove current toolkit files first
      TOOLKIT_HOOKS=(
        "pre-tool-use.sh"
        "post-tool-use.sh"
        "credential-guard.py"
        "agent-safety-gate.py"
        "project-detector.py"
      )

      for hook in "${TOOLKIT_HOOKS[@]}"; do
        if [ -f "$HOOKS_DIR/$hook" ]; then
          rm -f "$HOOKS_DIR/$hook"
          echo -e "  ${RED}Removed${NC} hooks/$hook"
        fi
      done

      # Restore files from backup
      if [ -d "$RESTORE_DIR/hooks" ]; then
        for f in "$RESTORE_DIR/hooks"/*; do
          if [ -f "$f" ]; then
            cp "$f" "$HOOKS_DIR/"
            echo -e "  ${GREEN}Restored${NC} hooks/$(basename "$f")"
          fi
        done
      fi

      for f in "$RESTORE_DIR"/*; do
        if [ -f "$f" ]; then
          fname=$(basename "$f")
          cp "$f" "$CLAUDE_DIR/$fname"
          echo -e "  ${GREEN}Restored${NC} $fname"
        fi
      done

      echo ""
      echo -e "${GREEN}Restore complete.${NC}"
      echo ""
      exit 0
    else
      echo "Invalid selection. Skipping restore."
    fi
  fi
fi

echo ""

# ── Selective removal ────────────────────────────────────────

echo "The uninstaller will remove toolkit-installed files but can"
echo "keep your personal configuration."
echo ""

printf "Keep your CLAUDE.md (personal instructions)? (y/n) [y]: "
read -r keep_claude_md
keep_claude_md=${keep_claude_md:-y}

printf "Keep your memory files (~/.claude/projects/)? (y/n) [y]: "
read -r keep_memory
keep_memory=${keep_memory:-y}

echo ""
echo -e "${YELLOW}The following will be removed:${NC}"

# Build removal list
TO_REMOVE=()

# Hooks (always removed)
TOOLKIT_HOOKS=(
  "$HOOKS_DIR/pre-tool-use.sh"
  "$HOOKS_DIR/post-tool-use.sh"
  "$HOOKS_DIR/credential-guard.py"
  "$HOOKS_DIR/agent-safety-gate.py"
  "$HOOKS_DIR/project-detector.py"
)
for f in "${TOOLKIT_HOOKS[@]}"; do
  if [ -f "$f" ]; then
    TO_REMOVE+=("$f")
  fi
done

# Config files (always removed)
TOOLKIT_CONFIGS=(
  "$CLAUDE_DIR/settings.json"
  "$CLAUDE_DIR/settings.local.json"
  "$CLAUDE_DIR/session-start.sh"
  "$CLAUDE_DIR/statusline-command.sh"
  "$CLAUDE_DIR/tidbits.txt"
)
for f in "${TOOLKIT_CONFIGS[@]}"; do
  if [ -f "$f" ]; then
    TO_REMOVE+=("$f")
  fi
done

# CLAUDE.md (conditional)
if [ "$keep_claude_md" != "y" ] && [ "$keep_claude_md" != "Y" ]; then
  if [ -f "$CLAUDE_DIR/CLAUDE.md" ]; then
    TO_REMOVE+=("$CLAUDE_DIR/CLAUDE.md")
  fi
fi

for f in "${TO_REMOVE[@]}"; do
  short=$(echo "$f" | sed "s|$HOME|~|")
  echo "  $short"
done

if [ "$keep_claude_md" = "y" ] || [ "$keep_claude_md" = "Y" ]; then
  echo ""
  echo -e "${GREEN}Keeping:${NC}"
  echo "  ~/.claude/CLAUDE.md"
fi
if [ "$keep_memory" = "y" ] || [ "$keep_memory" = "Y" ]; then
  echo "  ~/.claude/projects/ (memory files)"
fi

echo ""
printf "${RED}Proceed with uninstall? (y/n) [n]:${NC} "
read -r confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
  echo ""
  echo "Aborted. No files were removed."
  exit 0
fi

echo ""
echo -e "${YELLOW}Removing files...${NC}"

for f in "${TO_REMOVE[@]}"; do
  short=$(echo "$f" | sed "s|$HOME|~|")
  rm -f "$f"
  echo -e "  ${RED}Removed${NC} $short"
done

# Remove hooks dir if empty
if [ -d "$HOOKS_DIR" ] && [ -z "$(ls -A "$HOOKS_DIR" 2>/dev/null)" ]; then
  rmdir "$HOOKS_DIR"
  echo -e "  ${RED}Removed${NC} ~/.claude/hooks/ (empty)"
fi

# Remove logs dir
if [ -d "$CLAUDE_DIR/logs" ]; then
  printf "Remove log files (~/.claude/logs/)? (y/n) [n]: "
  read -r remove_logs
  if [ "$remove_logs" = "y" ] || [ "$remove_logs" = "Y" ]; then
    rm -rf "$CLAUDE_DIR/logs"
    echo -e "  ${RED}Removed${NC} ~/.claude/logs/"
  else
    echo -e "  ${GREEN}Kept${NC} ~/.claude/logs/"
  fi
fi

# Remove backup dirs
if [ ${#BACKUP_DIRS[@]} -gt 0 ]; then
  printf "Remove backup directories? (y/n) [n]: "
  read -r remove_backups
  if [ "$remove_backups" = "y" ] || [ "$remove_backups" = "Y" ]; then
    for d in "${BACKUP_DIRS[@]}"; do
      rm -rf "$d"
      echo -e "  ${RED}Removed${NC} $(basename "$d")"
    done
  else
    echo -e "  ${GREEN}Kept${NC} backup directories"
  fi
fi

echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  Uninstall complete.${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "Restart Claude Code for changes to take effect."
echo ""
