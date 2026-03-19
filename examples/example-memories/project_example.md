# Project: Project Alpha

## Overview
- **Repo:** github.com/[your-org]/project-alpha
- **Local path:** ~/Projects/Project Alpha
- **Stack:** [framework] + [database] + [deployment]
- **Status:** Active development

## Key Context
- Main branch: `main`
- Staging site: staging.example.com
- Production site: app.example.com
- Credentials: stored in project CLAUDE.md (not here -- never put credentials in memory files)

## Current State
- Working on v2.0 milestone
- Focus: user onboarding flow redesign
- Recent: completed API migration to v2 endpoints
- Blocked: waiting for design assets from design team

## Known Issues
- Test suite takes 8 minutes -- run specific test files when possible
- Legacy endpoint /api/v1/users still in use by mobile app -- don't remove
- Environment variable DATABASE_URL must be set or tests fail silently

## Architecture Notes
- Frontend: React app in /client directory
- Backend: Python API in /api directory
- Shared types: /shared/types directory
- Migrations: /api/migrations -- never modify after they've been applied to production
