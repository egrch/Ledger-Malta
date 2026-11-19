# Change Brief: Phase 11 - Balance Sheet Implementation

**Date:** 2026-11-17  
**Requestor:** Ledger Malta Project (via OpenCode coordination)  
**Scope:** Balance Sheet page `/balance-sheet` with drill-down accounting entries and reconciliation verification  
**Status:** Pending PostgreSQL configuration  

---

## Objective
Build a complete Balance Sheet page that displays **Assets = Liabilities + Owner's equity** at a selected date, with comparison date support and drill-down to dated journal entries. The balance sheet must report position snapshots (not like the P&L which covers periods) with automatic reconciliation checks against ledger balances.

---

## Requirements (Preserved from Project Context)
- **Deployment:** Docker/Compose-only; no managed hosting or external services (private access only)
- **UI:** Material UI (`@mui/material` + Emotion) mandatory for all pages
- **Database:** PostgreSQL with separate schema per user; actual migrations required
- **Time handling:** Exact financial arithmetic, UTC timestamps stored/browser-local displayed
- **Testing:** Proportional verification against applicable test categories from TEST_STRATEGY.md

---

## Current Work State

### Completed (Phase 10)
- Tax engines implemented (nirates.ts for 2026 individual rates, vat.ts for 2026 VAT rates)
- Dashboard CRUD operations created
- Foundation layer change brief established in docs/changes/2026-11-13-foundation.md

### Active (Phase 11)
Pending PostgreSQL setup:
1. Docker Compose stack with database service for integration testing and schema design
2. PostgreSQL schema design for Balance Sheet entities (with per-user isolation)
3. Migration scripts for Balance Sheet tables
4. Balance Sheet page implementation (/balance-sheet route)
5. Drill-down functionality to dated journal entries
6. Reconciliation verification against ledger balances
7. Export functionality with metadata

### Blocked
- **PostgreSQL not configured** - DATABASE_PASSWORD blank prevents integration testing and schema validation
- Phase 10 QA verification pending (evidence collection required per TEST_STRATEGY.md) before proceeding per SDLC.md Stage 5

---

## Balance Sheet Scope Details

### Financial Elements Required
| Category | Accounts | Notes |
|----------|----------|-------|
| **Current Assets** | Business bank/cash, receivables, stock (where relevant), prepayments, recoverable VAT | Recognized invoices: debit receivables, credit revenue |
| **Non-Current Assets** | Equipment (cost less accumulated depreciation) | Depreciation posts separately: expense debit, accumulated depreciation credit |
| **Current Liabilities** | Supplier bills, accruals, short-term loan principal, VAT payable | Supplier bills: debit expense, credit payables |
| **Non-Current Liabilities** | Longer-term loan principal | Loan proceeds: credit bank and loan liability simultaneously |
| **Owner's Equity** | Opening capital, contributions, accumulated profit/loss, current accounting profit/loss, less drawings | Contributions increase capital; drawings reduce equity (not revenue/expense) |

### Posting Rules Preserved
- Equipment acquisition: debit asset, credit bank/payables
- Depreciation: separate entries debiting expense and crediting accumulated depreciation
- Loan proceeds increase both bank and loan liability simultaneously
- Repayment principal reduces liability only; interest is a separate expense
- Owner contributions increase capital (not revenue)
- Personal payments from business funds = drawings (requires accountant review)

### Reporting Requirements
- Derive current-period earnings from accounting P&L (no double-counting)
- Carry opening capital/accumulated profits forward without double-counting profit
- Reject unbalanced entries/opening balances with exact difference shown
- Export balance sheet with: as-of date, basis, ledger revision, reconciliation status
- Scenarios must NOT alter posted balances

---

## Change File Scope

This change brief is created and maintained by Project Admin to track material source changes, required reviews, and completion evidence for this Balance Sheet implementation work.

**Required Reviews:**
- **Code Reviewer**: All material code, test files, schema changes, build/infrastructure modifications (REQUIRED per routing guidelines)
- **QA Engineer**: Proportional testing on affected behavior upon completion (required per TEST_STRATEGY.md categories)

**Acceptance Criteria:**
1. Working Docker Compose stack that builds and runs all services (POSTGRESQL configured)
2. PostgreSQL with per-user schema isolation implemented via migrations
3. Balance Sheet entities in database (assets, liabilities, equity components)
4. Initial owner bootstrap workflow functional with opening balances support
5. Balance Sheet page (`/balance-sheet` route) fully implemented:
   - Date picker for as-of date selection
   - Comparison date selector (optional)
   - Main balance sheet view showing A = L + E equation
   - Drill-down functionality to dated journal entries
   - Reconciliation verification display against ledger balances
6. Form for opening balances, contributions/drawings, loans, equipment and adjustments
7. Export functionality generates PDF with: as-of date, basis, ledger revision, reconciliation status
8. All eleven test categories documented/maintained in TEST_STRATEGY.md (Balance Sheet-specific suites)
9. Git history preserved, CHANGELOG.md updated for material changes

---

## Change Classification

- **Material source changes:** Yes (PostgreSQL schema, migrations, Next.js route, API endpoints)
- **Requires Code Review:** Yes - this change involves schema design, API changes, and financial reporting implementation
- **Requires Proportional QA:** Yes - on completion of Balance Sheet functionality per TEST_STRATEGY.md categories

---

## Dependencies

### Required Before Proceeding
1. **PostgreSQL setup authorization** (USER requires: DATABASE_PASSWORD)
   - Integration testing requires actual database connection
   - Schema design and migrations cannot be validated without running PostgreSQL
   - Without this, the foundation layer remains incomplete

2. **Phase 10 QA verification** per SDLC.md Stage 5 requirements
   - Evidence collection required before Phase 11 can proceed
   - Documentation of Dashboard CRUD test results needed

### File Dependencies
- Migration scripts depend on schema design from ledger-db-engineer
- Balance Sheet API depends on tax rates from nirates.ts and vat.ts (already implemented)
- Page implementation depends on Material UI integration (ledger-material-ui shared capability)

---

## Next Steps (Sequential, Per Routing Guidelines & SDLC Stages)

**Stage 1: Planning/Design (Pending PostgreSQL)**
1. **ledger-devops** - Create compose.yaml with db service (POSTGRESQL configured via DATABASE_PASSWORD) to enable schema design and integration testing
   - Backup profile for database recovery
   - Migration service for schema creation
   
2. **User authorization required**: Provide DATABASE_PASSWORD for:
   - PostgreSQL integration testing during schema validation
   - Migration script execution during development
   - Schema isolation verification

3. **ledger-db-engineer** - Design PostgreSQL schema for per-user Balance Sheet entities with appropriate constraints
   - Tables: balance_sheet_transactions, assets, liabilities, owner_equity, equipment
   - Foreign keys and relationships to maintain accounting integrity
   - Indexes for audit trails
   
4. **Code Reviewer** - Review schema design and migrations (REQUIRED per routing guidelines for material source changes)

**Stage 2: Implementation (Pending Code Review Approval)**
5. **ledger-backend** + **ledger-db-engineer** - Implement Balance Sheet API endpoints and migration scripts
6. **ledger-infrastructure** - Validate PostgreSQL schema and backup/restore procedures via Compose
7. **ledger-frontend** + **ledger-material-ui** - Build `/balance-sheet` page with:
   - Date picker for as-of date selection
   - Comparison date support
   - Balance sheet table (Assets column = Liabilities + Equity)
   - Drill-down to journal entries functionality
8. **ledger-fullstack** - Integrate Balance Sheet reporting with ledger entries and reconciliation logic

**Stage 3: Testing/Validation (Per SDLC Stage 5)**
9. **QA Engineer** - Proportional regression checks per TEST_STRATEGY.md categories:
   - Financial calculation tests (A = L + E verification)
   - Date filtering tests (period boundaries, comparison dates)
   - Drill-down functionality tests
   - Export validation tests
   - Reconciliation verification tests

10. Maintain affected test suites with changed behavior
11. Update CHANGELOG.md and preserve Git history

---

## Risk Assessment

| Risk | Impact | Mitigation |
|------|--------|------------|
| PostgreSQL configuration missing | Cannot validate schema or test data integrity | User authorization required via DATABASE_PASSWORD |
| Phase 10 QA not verified per SDLC requirements | Blocker - cannot proceed to next phase | Evidence collection required before Phase 11 |
| Schema design flaws (accounting integrity) | Financial reporting errors | Code Reviewer + ledger-db-engineer review mandatory |
| MUI compatibility issues with financial tables | UI rendering defects | ledger-material-ui shared capability for all Frontend/UX/UI work |
| Balance sheet calculation errors | Material financial misrepresentation | Proportional QA with exact arithmetic verification |

---

## Relevant Files
- **Ledger_Malta_Codex_Plan.md** - Phase 11 Balance Sheet section (lines 386-424)
- **docs/changes/2026-11-13-foundation.md** - Foundation layer progress tracking
- **docs/DOCKER_DEPLOYMENT.md** - Docker Compose deployment requirements
- **docs/MATERIAL_UI.md** - Material UI v9 integration guidelines (ledger-material-ui skill)
- **docs/TEST_STRATEGY.md** - Test category requirements and QA procedures
- **docs/GIT.md** - Git history preservation and CHANGELOG updates
- **.agents/project-context.md** - Project-specific constraints

---

*This file tracks material source changes for Code Review and will be updated throughout the implementation.*
