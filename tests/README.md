# Ledger Malta Test Suite Inventory

This directory contains all 11 required test suites for Ledger Malta application build.
These are scaffolding files only - no actual implementation exists yet.

## Suite Categories (11 Total)

| # | Suite | Purpose | Owner | Evidence Required |
|---|-------|---------|-------|-------------------|
| 1 | Unit Testing | Pure tax/NI rules, arithmetic validation | Backend Developer | Independent expected values from independently checked rules |
| 2 | Integration Testing | Services, migrations, API auth, export pipeline | Backend/DB Developer | Live PostgreSQL adapter evidence |
| 3 | System Testing | Full app runtime behavior | Fullstack Developer | Assembled runtime in intended configuration |
| 4 | UAT (Acceptance) | Business scenarios with human validation | QA Engineer + Tax Validator | Human reviewer acceptance on tax rules |
| 5 | E2E Testing | Browser automation through user journeys | Frontend Developer | Automated browser outcomes + artifacts |
| 6 | Regression Testing | Defect fixes and stability gates | Fullstack/Backend Developer | Linked defect IDs in same review |
| 7 | Smoke & Sanity Testing | Build/start/read-only gate checks | DevOps/QA Engineer | Fast green/red verification |
| 8 | Performance Testing | Load, timing, PDF generation budgets | DevOps/Fullstack Developer | Reproducible workloads + measurable budgets |
| 9 | Security Testing | Authz, injection, data isolation | Security/Backend Developer | Negative tests + audit logs |
| 10 | Usability Testing | UX, accessibility, task completion | UX/UI + QA Engineer | Observed problems + severity fixes |
| 11 | Compatibility Testing | Browser/device matrix, SSR/hydration | Frontend DevOps | Explicit browser/OS/runtime matrix |

## Container Deployment Requirements

All live tests (Integration, System, E2E, Performance, Security) require:
- Docker Compose with isolated PostgreSQL volumes
- Fictional data only - no real user accounts
- Private access enforcement verified in deployment config

## Test Evidence Policy

- Create suites on first change to behavior/contracts/rules/templates/runtime
- Update existing suites whenever behavior changes
- No placeholder/skipped tests count as completed
- UAT requires actual human reviewer (Codex cannot self-certify tax law)
- All fixtures from independently checked rules, never from implementation output

## Next Steps

1. Populate each suite with minimal framework structure
2. Add fixture provenance notes (independently verified values only)
3. Document expected behavior for each test category
