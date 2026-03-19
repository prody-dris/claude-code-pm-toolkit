#!/bin/bash
# ============================================================
# Claude Code PM Toolkit -- Setup Wizard
# ============================================================
# Interactive setup that asks questions and generates a fully
# customized configuration. Run this instead of manually
# editing placeholders after install.
#
# Usage: ./setup-wizard.sh
# No sudo required. No external dependencies beyond bash/python3.
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"

# ── Helper functions ─────────────────────────────────────────

prompt_with_default() {
  local prompt_text="$1"
  local default_val="$2"
  local result

  if [ -n "$default_val" ]; then
    printf "${CYAN}%s${NC} [${BOLD}%s${NC}]: " "$prompt_text" "$default_val"
  else
    printf "${CYAN}%s${NC}: " "$prompt_text"
  fi
  read -r result
  if [ -z "$result" ]; then
    echo "$default_val"
  else
    echo "$result"
  fi
}

prompt_choice() {
  local prompt_text="$1"
  shift
  local options=("$@")
  local default_idx=0

  echo ""
  printf "${CYAN}%s${NC}\n" "$prompt_text"
  for i in "${!options[@]}"; do
    local marker="  "
    if [ "$i" -eq "$default_idx" ]; then
      marker="> "
      printf "  ${BOLD}%d) %s (default)${NC}\n" $((i + 1)) "${options[$i]}"
    else
      printf "  %d) %s\n" $((i + 1)) "${options[$i]}"
    fi
  done
  printf "Choice [1]: "
  read -r choice

  if [ -z "$choice" ]; then
    echo "${options[0]}"
  elif [ "$choice" -ge 1 ] 2>/dev/null && [ "$choice" -le "${#options[@]}" ] 2>/dev/null; then
    echo "${options[$((choice - 1))]}"
  else
    echo "${options[0]}"
  fi
}

# ── Header ───────────────────────────────────────────────────

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Claude Code PM Toolkit -- Setup Wizard${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""
echo "This wizard will ask you a few questions and generate a"
echo "fully customized configuration. Takes about 2 minutes."
echo ""
echo "Press Enter to accept the default value shown in [brackets]."
echo ""

# ── Questions ────────────────────────────────────────────────

echo -e "${YELLOW}--- About You ---${NC}"
echo ""

USER_NAME=$(prompt_with_default "Your name" "$(whoami)")
USER_ROLE=$(prompt_with_default "Your role" "Product Manager")
USER_COMPANY=$(prompt_with_default "Your company name" "My Company")

TECH_LEVEL=$(prompt_choice "Your technical level" \
  "Non-technical (Claude writes all code, never asks you to edit)" \
  "Semi-technical (you can read code but prefer Claude to write it)" \
  "Technical (you write code but use Claude to move faster)")

USER_DOMAIN=$(prompt_with_default "Your domain / industry" "B2B SaaS")

echo ""
echo -e "${YELLOW}--- Your Products ---${NC}"
echo ""
echo "List the products/projects you work on (comma-separated)."
echo "Example: Dashboard Pro, Mobile App, Admin Portal"
PRODUCTS_RAW=$(prompt_with_default "Products" "Product Alpha, Product Beta")

echo ""
echo -e "${YELLOW}--- Tech Stack ---${NC}"
echo ""

FRAMEWORK=$(prompt_choice "Primary framework" \
  "React + Node.js" \
  "Next.js" \
  "Django (Python)" \
  "Rails (Ruby)" \
  "Flask (Python)" \
  "Laravel (PHP)" \
  "Frappe / ERPNext" \
  "Vue + Node.js" \
  "Other")
if [ "$FRAMEWORK" = "Other" ]; then
  FRAMEWORK=$(prompt_with_default "Specify your framework" "Custom")
fi

DEPLOYMENT=$(prompt_with_default "Deployment platform" "Vercel")
INFRA=$(prompt_with_default "Infrastructure" "Docker")

echo ""
echo -e "${YELLOW}--- Tools ---${NC}"
echo ""

TRACKER=$(prompt_choice "Project tracking tool" \
  "Linear" \
  "Jira" \
  "Asana" \
  "GitHub Issues" \
  "Notion" \
  "Other")
if [ "$TRACKER" = "Other" ]; then
  TRACKER=$(prompt_with_default "Specify your tracking tool" "GitHub Issues")
fi

CODE_HOST=$(prompt_choice "Code hosting" \
  "GitHub" \
  "GitLab" \
  "Bitbucket" \
  "Other")
if [ "$CODE_HOST" = "Other" ]; then
  CODE_HOST=$(prompt_with_default "Specify your code host" "GitHub")
fi

COMM_TOOL=$(prompt_choice "Communication tool" \
  "Slack" \
  "Microsoft Teams" \
  "Discord" \
  "Other")
if [ "$COMM_TOOL" = "Other" ]; then
  COMM_TOOL=$(prompt_with_default "Specify your communication tool" "Slack")
fi

CALENDAR_TOOL=$(prompt_choice "Calendar" \
  "Google Calendar" \
  "Outlook / Microsoft 365" \
  "Apple Calendar" \
  "Other")
if [ "$CALENDAR_TOOL" = "Other" ]; then
  CALENDAR_TOOL=$(prompt_with_default "Specify your calendar" "Google Calendar")
fi

echo ""
echo -e "${YELLOW}--- Project Directories ---${NC}"
echo ""
echo "Where are your code repositories stored?"
echo "Comma-separated paths. The setup wizard will scan these"
echo "directories and add any subdirectories to project-detector."
PROJECTS_DIR_RAW=$(prompt_with_default "Project directories" "$HOME/Projects")

# ── Parse inputs ─────────────────────────────────────────────

# Parse technical level into CLAUDE.md-friendly text
case "$TECH_LEVEL" in
  "Non-technical"*)
    TECH_LEVEL_TEXT="Non-technical. Never ask me to write, edit, or run code myself."
    SESSION_TECH_TEXT="${USER_NAME} is a non-technical ${USER_ROLE}. Write all code from scratch. Never ask to make edits manually."
    ;;
  "Semi-technical"*)
    TECH_LEVEL_TEXT="Semi-technical. I can read code but prefer Claude to write it."
    SESSION_TECH_TEXT="${USER_NAME} is semi-technical. Write complete code but feel free to explain key decisions."
    ;;
  "Technical"*)
    TECH_LEVEL_TEXT="Technical. I can write code but use Claude to move faster."
    SESSION_TECH_TEXT="${USER_NAME} is technical. Code snippets and explanations are fine."
    ;;
esac

# Parse products into list items
IFS=',' read -ra PRODUCTS_ARRAY <<< "$PRODUCTS_RAW"
PRODUCTS_MD=""
for p in "${PRODUCTS_ARRAY[@]}"; do
  p_trimmed=$(echo "$p" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  PRODUCTS_MD="${PRODUCTS_MD}- **${p_trimmed}** -- [add description]\n"
done

# Parse project directories and build PROJECT_MAP
IFS=',' read -ra PROJ_DIRS <<< "$PROJECTS_DIR_RAW"
PROJECT_MAP_ENTRIES=""
FIRST_PROJECTS_DIR=""
for dir in "${PROJ_DIRS[@]}"; do
  dir_trimmed=$(echo "$dir" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  dir_expanded=$(eval echo "$dir_trimmed")
  if [ -z "$FIRST_PROJECTS_DIR" ]; then
    FIRST_PROJECTS_DIR="$dir_expanded"
  fi
  if [ -d "$dir_expanded" ]; then
    for subdir in "$dir_expanded"/*/; do
      if [ -d "$subdir" ]; then
        folder_name=$(basename "$subdir")
        # Create a lowercase shorthand (replace spaces and hyphens with nothing)
        shorthand=$(echo "$folder_name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
        PROJECT_MAP_ENTRIES="${PROJECT_MAP_ENTRIES}    \"${shorthand}\": \"${folder_name}\",\n"
      fi
    done
  fi
done

if [ -z "$FIRST_PROJECTS_DIR" ]; then
  FIRST_PROJECTS_DIR="$HOME/Projects"
fi

# ── Summary ──────────────────────────────────────────────────

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Configuration Summary${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""
echo -e "  ${BOLD}Name:${NC}           $USER_NAME"
echo -e "  ${BOLD}Role:${NC}           $USER_ROLE at $USER_COMPANY"
echo -e "  ${BOLD}Technical:${NC}      $TECH_LEVEL"
echo -e "  ${BOLD}Domain:${NC}         $USER_DOMAIN"
echo -e "  ${BOLD}Products:${NC}       $PRODUCTS_RAW"
echo -e "  ${BOLD}Framework:${NC}      $FRAMEWORK"
echo -e "  ${BOLD}Deployment:${NC}     $DEPLOYMENT"
echo -e "  ${BOLD}Infra:${NC}          $INFRA"
echo -e "  ${BOLD}Tracking:${NC}       $TRACKER"
echo -e "  ${BOLD}Code hosting:${NC}   $CODE_HOST"
echo -e "  ${BOLD}Communication:${NC}  $COMM_TOOL"
echo -e "  ${BOLD}Calendar:${NC}       $CALENDAR_TOOL"
echo -e "  ${BOLD}Projects dir:${NC}   $PROJECTS_DIR_RAW"
echo ""
echo "The wizard will generate:"
echo "  1. ~/.claude/CLAUDE.md          (customized global instructions)"
echo "  2. ~/.claude/hooks/project-detector.py (with your project map)"
echo "  3. ~/.claude/session-start.sh   (with your name and role)"
echo ""
printf "Proceed? (y/n) [y]: "
read -r proceed
if [ "$proceed" = "n" ] || [ "$proceed" = "N" ]; then
  echo ""
  echo "Aborted. No files were modified."
  exit 0
fi

echo ""

# ── Generate CLAUDE.md ───────────────────────────────────────

echo -e "${YELLOW}Generating CLAUDE.md...${NC}"

# Read the template and do substitutions
if [ ! -f "$SCRIPT_DIR/templates/CLAUDE.md" ]; then
  echo -e "${RED}ERROR: templates/CLAUDE.md not found. Run from the toolkit directory.${NC}"
  exit 1
fi

CLAUDE_MD_CONTENT=$(cat "$SCRIPT_DIR/templates/CLAUDE.md")

# Replace placeholders
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s/\[YOUR_NAME\]/${USER_NAME}/g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s/\[YOUR_ROLE\]/${USER_ROLE}/g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s/\[YOUR_COMPANY\]/${USER_COMPANY}/g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s/\[YOUR_DOMAIN\]/${USER_DOMAIN}/g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s/\[YOUR_TECHNICAL_LEVEL\]/${TECH_LEVEL_TEXT}/g")

# Replace tech stack placeholders
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., React, Django, Rails, Frappe, Next.js, Flask, Laravel\]|${FRAMEWORK}|g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., Vercel, AWS, Heroku, self-hosted, Fly.io\]|${DEPLOYMENT}|g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., Docker, Kubernetes, bare metal, serverless\]|${INFRA}|g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., Linear, Jira, Asana, Notion, GitHub Issues\]|${TRACKER}|g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., GitHub, GitLab, Bitbucket\]|${CODE_HOST}|g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., Slack, Teams, Discord\]|${COMM_TOOL}|g")
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed "s|\[e.g., Google Calendar, Outlook\]|${CALENDAR_TOOL}|g")

# Replace product placeholders with actual products
# First, remove the example product lines and the example comment block
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed '/^\- \*\*\[Product Alpha\]\*\*/d')
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed '/^\- \*\*\[Product Beta\]\*\*/d')
CLAUDE_MD_CONTENT=$(echo "$CLAUDE_MD_CONTENT" | sed '/^\- \*\*\[Product Gamma\]\*\*/d')

# Insert actual products after the "Products I Work On" customize comment
PRODUCTS_SED=""
for p in "${PRODUCTS_ARRAY[@]}"; do
  p_trimmed=$(echo "$p" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  PRODUCTS_SED="${PRODUCTS_SED}- **${p_trimmed}** -- [add description]\n"
done

# Write to a temp file for multi-line sed operations
TMPFILE=$(mktemp)
echo "$CLAUDE_MD_CONTENT" > "$TMPFILE"

# Insert products after the customize comment for products
python3 -c "
import re
with open('$TMPFILE', 'r') as f:
    content = f.read()

# Replace the product placeholder area
products_text = '''$(for p in "${PRODUCTS_ARRAY[@]}"; do
  p_trimmed=$(echo "$p" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  echo "- **${p_trimmed}** -- [add description]"
done)'''

# Find and replace the example block
content = re.sub(
    r'<!-- Examples:\n.*?API Gateway.*?integrations -->\n?',
    '',
    content,
    flags=re.DOTALL
)

# Insert products after the customize comment
content = content.replace(
    '     context when you reference them by name. Add or remove entries as needed. -->',
    '     context when you reference them by name. Add or remove entries as needed. -->\n' + products_text,
)

with open('$TMPFILE', 'w') as f:
    f.write(content)
"

mkdir -p "$CLAUDE_DIR"
cp "$TMPFILE" "$CLAUDE_DIR/CLAUDE.md"
rm -f "$TMPFILE"

echo -e "  ${GREEN}~/.claude/CLAUDE.md -- generated${NC}"

# ── Generate project-detector.py ─────────────────────────────

echo -e "${YELLOW}Generating project-detector.py...${NC}"

if [ ! -f "$SCRIPT_DIR/hooks/project-detector.py" ]; then
  echo -e "${RED}ERROR: hooks/project-detector.py not found.${NC}"
  exit 1
fi

# Build the PROJECT_MAP Python dict
PROJECT_MAP_PY="PROJECT_MAP = {\n"
for dir in "${PROJ_DIRS[@]}"; do
  dir_trimmed=$(echo "$dir" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  dir_expanded=$(eval echo "$dir_trimmed")
  if [ -d "$dir_expanded" ]; then
    for subdir in "$dir_expanded"/*/; do
      if [ -d "$subdir" ]; then
        folder_name=$(basename "$subdir")
        shorthand=$(echo "$folder_name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
        PROJECT_MAP_PY="${PROJECT_MAP_PY}    \"${shorthand}\": \"${folder_name}\",\n"
      fi
    done
  fi
done
PROJECT_MAP_PY="${PROJECT_MAP_PY}}"

# Read the template and replace PROJECT_MAP and PROJECTS_DIR
DETECTOR_TMPFILE=$(mktemp)
cp "$SCRIPT_DIR/hooks/project-detector.py" "$DETECTOR_TMPFILE"

python3 -c "
import re

with open('$DETECTOR_TMPFILE', 'r') as f:
    content = f.read()

# Replace the PROJECT_MAP block
new_map = '''PROJECT_MAP = {
$(for dir in "${PROJ_DIRS[@]}"; do
  dir_trimmed=$(echo "$dir" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  dir_expanded=$(eval echo "$dir_trimmed")
  if [ -d "$dir_expanded" ]; then
    for subdir in "$dir_expanded"/*/; do
      if [ -d "$subdir" ]; then
        folder_name=$(basename "$subdir")
        shorthand=$(echo "$folder_name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
        echo "    \"${shorthand}\": \"${folder_name}\","
      fi
    done
  fi
done)
}'''

content = re.sub(
    r'PROJECT_MAP = \{.*?\}',
    new_map,
    content,
    flags=re.DOTALL
)

# Replace PROJECTS_DIR
content = re.sub(
    r'PROJECTS_DIR = os\.path\.expanduser\(.*?\)',
    'PROJECTS_DIR = os.path.expanduser(\"${FIRST_PROJECTS_DIR}\")',
    content
)

with open('$DETECTOR_TMPFILE', 'w') as f:
    f.write(content)
"

mkdir -p "$HOOKS_DIR"
cp "$DETECTOR_TMPFILE" "$HOOKS_DIR/project-detector.py"
chmod +x "$HOOKS_DIR/project-detector.py"
rm -f "$DETECTOR_TMPFILE"

echo -e "  ${GREEN}~/.claude/hooks/project-detector.py -- generated${NC}"

# ── Generate session-start.sh ────────────────────────────────

echo -e "${YELLOW}Generating session-start.sh...${NC}"

if [ ! -f "$SCRIPT_DIR/hooks/session-start.sh" ]; then
  echo -e "${RED}ERROR: hooks/session-start.sh not found.${NC}"
  exit 1
fi

SESSION_TMPFILE=$(mktemp)
cp "$SCRIPT_DIR/hooks/session-start.sh" "$SESSION_TMPFILE"

# Replace the placeholders in session-start.sh
sed -i.bak "s/\[YOUR_NAME\] -- \[YOUR_ROLE\] at \[YOUR_COMPANY\]/${USER_NAME} -- ${USER_ROLE} at ${USER_COMPANY}/g" "$SESSION_TMPFILE"
sed -i.bak "s/\[YOUR_NAME\] is a non-technical PM\. Write all code from scratch\. Never ask to make edits manually\./${SESSION_TECH_TEXT}/g" "$SESSION_TMPFILE"
rm -f "${SESSION_TMPFILE}.bak"

cp "$SESSION_TMPFILE" "$CLAUDE_DIR/session-start.sh"
chmod +x "$CLAUDE_DIR/session-start.sh"
rm -f "$SESSION_TMPFILE"

echo -e "  ${GREEN}~/.claude/session-start.sh -- generated${NC}"

# ── Run install.sh ───────────────────────────────────────────

echo ""
echo -e "${YELLOW}Running install.sh to copy remaining files...${NC}"
echo ""

# Check if install.sh exists
if [ -f "$SCRIPT_DIR/install.sh" ]; then
  # Run install but skip the files we already generated (CLAUDE.md, project-detector.py, session-start.sh)
  # We'll just run it and let the user choose to overwrite or not
  bash "$SCRIPT_DIR/install.sh"
else
  echo -e "${YELLOW}install.sh not found. Skipping -- your customized files are already in place.${NC}"
fi

# ── Done ─────────────────────────────────────────────────────

echo ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  Setup complete!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo ""
echo "Your customized configuration is ready at ~/.claude/"
echo ""
echo "Next steps:"
echo "  1. Review ~/.claude/CLAUDE.md and add product descriptions"
echo "  2. Run ./validate.sh to verify everything is working"
echo "  3. Restart Claude Code -- your new setup takes effect immediately"
echo ""
