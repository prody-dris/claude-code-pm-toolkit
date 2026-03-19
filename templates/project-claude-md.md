# [PROJECT_NAME] -- Project CLAUDE.md

# ============================================================
# This file lives at the root of each project repo.
# Claude reads it automatically when working in this directory.
# It contains project-specific context, rules, and credentials.
# ============================================================

## Project Overview
- **Name:** [PROJECT_NAME]
- **Description:** [What this project does in 1-2 sentences]
- **Repo:** [GitHub URL]
- **Status:** [Active / Maintenance / Legacy]

## Architecture
# Describe the high-level architecture so Claude understands the codebase.
- **Frontend:** [e.g., React + TypeScript, served from /client]
- **Backend:** [e.g., Python FastAPI, served from /api]
- **Database:** [e.g., PostgreSQL via SQLAlchemy]
- **Key directories:**
  - `/src` -- main application code
  - `/tests` -- test suite
  - `/docs` -- documentation

## Development Setup
# How to run this project locally.
```bash
# Example:
# npm install && npm run dev
# or: docker-compose up
# or: bench start
```

## Key Files
# List the most important files Claude should know about.
- `src/main.py` -- application entry point
- `src/config.py` -- configuration management
- `tests/conftest.py` -- test fixtures

## Branch Strategy
- **Main branch:** `main`
- **Feature branches:** `feature/[description]`
- **Deploy from:** `main` (auto-deploys via CI/CD)

## Project-Specific Rules
# Add rules that apply ONLY to this project.
# These supplement (never override) the global safety rules.
- Always run tests before committing: `npm test` / `pytest`
- Never modify migration files after they've been applied
- [Add your own project-specific rules]

## Credentials
# ============================================================
# CREDENTIALS GO HERE -- this is one of the ONLY safe places.
# This file should be in .gitignore if it contains secrets.
# Alternatively, reference .env files:
# "API credentials are in .env (not committed to git)"
# ============================================================
#
# Example:
# - GitHub PAT: stored in .env as GITHUB_TOKEN
# - API Key: stored in .env as API_KEY
# - Database: stored in .env as DATABASE_URL

## Known Issues / Gotchas
# Things Claude should be aware of when working on this project.
- [e.g., "The /legacy endpoint uses an old API format -- don't modernize it"]
- [e.g., "Tests are flaky on CI -- retry once before investigating"]

## Recent Context
# Update this section with current sprint/milestone context.
# This helps Claude understand what you're working on right now.
- **Current milestone:** [e.g., "v2.0 launch -- due March 30"]
- **Current focus:** [e.g., "User onboarding flow redesign"]
- **Blocked on:** [e.g., "Waiting for API access from partner"]
