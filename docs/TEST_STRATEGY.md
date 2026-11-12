# Required test suites and maintenance

The later Codex application build must create and maintain all suites below. These are delivery requirements, not a claim that an application or its tests already exists. Use the repository's compatible tooling; keep reusable fictional fixtures and independent expected results. The original plan's numerical, form, Profile, balance-sheet and timezone cases remain required.

Use `docs/SDLC.md` and plan section 16 to organize this work by Planning, Requirements/Analysis, Design, Implementation, Testing/Validation, Private Deployment and Maintenance. Test categories are mapped across those stages, with early acceptance/test design, implementation evidence and ongoing maintenance.

| Suite | Required coverage | Suggested location / evidence |
| --- | --- | --- |
| Unit Testing | Pure tax/NI rules, band/minimum/cap boundaries, exact rounding, ledger balancing/posting validation, form transformations, date-only versus instant helpers | `tests/unit/`; deterministic isolated tests with independent expected values |
| Integration Testing | Services with repository/adapters, migrations and tenant resolver, API validation/authentication, PDF template/hash/mapping/export pipeline | `tests/integration/`; real compatible PostgreSQL for live-adapter/isolation cases, not browser-storage substitutes |
| System Testing | The assembled app in its intended runtime/configuration: data lifecycle, reports, form drafts, export, error/recovery and persistence across modules | `tests/system/`; explicitly identify demo versus live environment and tested configuration |
| Acceptance Testing (UAT) | Business scenarios for a sole trader: Profile/residency, records, tax/NI assumptions, reconciled P&L/balance sheet, missing/stale form review and private access | `tests/uat/`; scripted scenarios, expected outcomes, reviewer/date and accepted/rejected/unresolved results; human acceptance and qualified tax-rule validation remain distinct |
| End-to-End (E2E) Testing | Browser journeys through navigation, editable sample data, invoice payment/reversal, expenses/deductions, recalculation, balance sheet, Profile save, draft preview/export and reload; authenticated paths when live | `tests/e2e/`; automated browser outcomes and downloadable artifacts checked against source values |
| Regression Testing | Permanent cases for fixed defects and critical tax/NI, postings, isolation, form/version, identity and timezone behavior | `tests/regression/` or tagged existing suites; link each fixed defect to its regression case instead of duplicating every test |
| Smoke & Sanity Testing | Fast build/start/route/assets/private-access checks and one representative seeded workflow; focused verification after a small fix | `tests/smoke/`, `tests/sanity/`; safe post-deploy read-only checks and targeted fix evidence |
| Performance Testing | Large fictional record sets, filters/report calculation, ledger queries, PDF generation, API latency/concurrency and UI responsiveness | `tests/performance/`; reproducible workload/data size, runtime, budgets, baseline and results. Agree measurable budgets before claiming a pass; test an isolated permitted environment |
| Security Testing | Threat model, authentication/authorization, cross-user list/read/edit/delete/export, schema injection/leakage, SQL parameters, XSS/CSRF as applicable, malicious imports/exports, secrets/PII, dependency and configuration checks | `tests/security/`; automated negative tests plus risk-based review. Live isolation requires real identity/DB evidence; test fixtures and logs must not expose real identifiers |
| Usability Testing | Realistic task completion, clear cash/accounting/tax distinctions, Profile/residency questions, assumption/error text, form review, keyboard/screen-reader use and focus behavior | `tests/usability/`; task scripts, observed problems, severity and fixes; MUI components still need app-level accessibility review |
| Compatibility Testing | Current supported Chrome/Firefox/Safari and mobile layouts; browser locale/timezone/DST, date-only round-trips, zoom, PDF rendering and target runtime/driver behavior | `tests/compatibility/`; explicit browser/OS/device/runtime/version matrix and results, including actual Next.js/Node Docker MUI/Emotion SSR/hydration/build checks |

## Create, update and run policy

Project Admin records impacted suites in each material change brief and assigns QA plus the responsible implementation role. Create the relevant suite with its feature, update it whenever behavior/contracts/rules/templates/runtime change, and add a regression case for a fixed defect where meaningful. Update fixture provenance and expected results from independently checked rules rather than copying implementation outputs. The complete set of suites must exist by the relevant application release gates; placeholder/empty/skipped tests are not completed suites.

Frontend owns component checks with QA; Backend/DB own meaningful calculation, API, mapping, migration and isolation fixtures; Fullstack covers cross-layer behavior; DevOps wires reproducible execution into CI; Code Reviewer checks requirement coverage and test quality. QA owns the strategy, suite inventory, results and unresolved gaps. UAT requires an actual user's/reviewer's decisions; Codex cannot self-certify Maltese tax law or invent human acceptance.

For each change, run affected unit/integration tests and targeted regression/sanity checks. Before merging material application code, run the configured type/lint/build checks, meaningful automated regression gates and Code Reviewer review. Before a private release, run smoke, relevant system/E2E and security checks; run performance/compatibility/usability checks at their feature/release gates and when affected. Manual UAT results are recorded before calling a feature accepted. A documentation-only update needs proportional document/package checks; it does not run or fabricate an absent application suite.

Keep CI jobs separated into fast per-change gates and appropriate broader/manual suites. Never run destructive tests against real user accounts, tax submissions, government portals or production data. Use disposable tenants/databases and fictional IDs. A private access test must verify the configured audience; changing the audience is not a test workaround.

## Evidence and completion

Maintain a suite inventory with owners, commands, environments, fixtures, last result and known gaps. Record passed/failed/skipped/unrun separately and keep reports/artifacts reproducible. Do not mark live-DB isolation, a supported browser or form population passed from an unrelated demo test. Test changes belong in the same review as their feature/fix, and material behavior/test changes need a `CHANGELOG.md` entry.

## Container deployment gates

Create Docker/Compose integration and system checks for one-file startup, health/migration/owner gates, real PostgreSQL persistence, unpublished database ports, private app access, volume durability, missing-secret/migration/DB failures and consistent DB/document restore. Run E2E and applicable performance/security/compatibility checks against built images. Use isolated fictional-data Compose projects and volumes. The deployment contract is `docs/DOCKER_DEPLOYMENT.md`; browser storage cannot satisfy these gates.
