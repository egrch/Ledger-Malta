# Change Brief: Foundation Layer

**Date:** 2026-11-13  
**Requestor:** Ledger Malta Project (via OpenCode coordination)  
**Scope:** Create runnable application foundation  
**Status:** In Progress  

---

## Objective
Build a complete, runnable application foundation including Docker Compose stack, Next.js with Material UI, PostgreSQL with user-isolated schemas, migrations, and private owner authentication.

---

## Requirements (Preserved from Project Context)
- **Deployment:** Docker/Compose-only; no managed hosting or external services (private access only)
- **UI:** Material UI (`@mui/material` + Emotion) mandatory for all pages
- **Database:** PostgreSQL with separate schema per user; actual migrations required
- **Time handling:** Exact financial arithmetic, UTC timestamps stored/browser-local displayed
- **Testing:** Complete all eleven test categories from TEST_STRATEGY.md

---

## Current Work State

### Completed
- Read and understand routing guidelines (`routing.md`)
- Reviewed project constraints in `.agents/project-context.md`
- Read DOCKER_DEPLOYMENT.md and TEST_STRATEGY.md for deployment and testing policies
- Created this change brief to track progress

### Active
Creating foundation layer with:
1. Docker Compose stack (db, migrate, app services + backup profile)
2. PostgreSQL schema design (per-user isolation)
3. Initial migrations for owner bootstrap
4. Next.js application structure with Material UI integration

### Blocked
- None

---

## Change File Scope

This change brief is created and maintained by Project Admin to track material source changes, required reviews, and completion evidence for this foundation layer work.

**Required Reviews:**
- Code Reviewer: All material code, test files, schema changes, build/infrastructure modifications
- QA Engineer: Proportional testing on affected behavior upon completion

**Acceptance Criteria:**
1. Working Docker Compose stack that builds and runs all services
2. PostgreSQL with per-user schema isolation implemented via migrations
3. Initial owner bootstrap workflow functional
4. Material UI integrated into Next.js application structure
5. All eleven test categories documented in TEST_STRATEGY.md
6. Git history preserved, CHANGELOG.md updated for material changes

**Change Classification:**
- **Material source changes:** Yes (Docker Compose files, Next.js package.json, migration scripts)
- **Requires Code Review:** Yes - this change involves build, schema, and infrastructure modifications
- **Requires Proportional QA:** Yes - on completion of behavioral components

---

## Next Steps (Sequential, Per Routing Guidelines)

1. **ledger-devops** - Create compose.yaml with db, migrate, app services + backup profile
2. **ledger-infrastructure** - Design PostgreSQL schema for per-user isolation
3. **ledger-backend + ledger-db-engineer** - Implement initial migrations for owner bootstrap
4. **ledger-frontend + ledger-material-ui** - Integrate Material UI into Next.js structure
5. **Code Reviewer** - Review all material source changes (triggered by this change file)
6. **QA Engineer** - Proportional regression checks on completed behavioral components

---

*This file tracks material source changes for Code Review and will be updated throughout the implementation.*
