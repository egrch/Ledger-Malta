# Role routing

Inspect the actual task and files; keywords alone are insufficient. Status and simple documentation requests may use Project Admin only. A selected QA role may recommend manual review rather than writing tests.

Whenever Frontend or UX/UI is selected, or Fullstack/QA handles a UI integration/review, also load `ledger-material-ui`. This shared capability enforces the required MUI components, theme and runtime checks; it does not create another role or authorize an app build. Pure API/DB/finance routes omit it unless UI behavior changes. A substantial UI architecture plan may consult it even though a simple documentation edit remains Admin-only.

Select Code Reviewer for material code/test/schema/security/build/infrastructure changes and explicit code reviews. Planning-only work does not imply an application-code review; review actual files when source/tooling code changes. Reviewers inspect requirements, diffs, risks and test quality; QA verifies relevant suites. Maintain affected suites and the changelog with changes. A release without source changes needs existing review evidence rather than an unrelated code audit.

| Impact | Lead / required roles | Add when needed |
| --- | --- | --- |
| New layout, navigation or form flow | UX/UI + Frontend; QA for changed behavior | Backend for contract changes; DB for persistence; Fullstack for integration |
| Component/state/browser timezone bug | Frontend + QA | Backend for timestamps/API; UX/UI for interaction/design changes |
| MUI theme, components, styling or SSR integration | Frontend + shared Material UI + QA | UX/UI for design tokens/flows; Fullstack for runtime/client/server integration |
| Code/PR review or material source change | Code Reviewer + responsible role; QA for affected behavior | DB/Backend/Frontend expertise when relevant |
| API, calculation, ledger or PDF mapping | Backend + QA | Frontend if visible behavior changes; DB for stored format/migrations; Fullstack for a vertical feature |
| Schema, tenant isolation or data migration | DB Engineer + Backend + QA | Fullstack/Frontend for changed contracts; Infrastructure for connectivity |
| Feature crossing UI and API/data | Fullstack coordinates Frontend + Backend + QA | DB, UX/UI, Infrastructure or DevOps only when affected |
| CI/build/release/observability | DevOps + proportionate QA | Infrastructure for runtime/hosting/secret binding changes |
| Hosting, database connectivity, storage or recovery topology | Infrastructure + DevOps + QA | DB for migration/recovery; Backend for driver/runtime changes |
| Dockerfile or Compose startup/build/topology | DevOps + QA; Infrastructure for Compose services/networks/volumes | Code Reviewer for material source changes; DB/Backend/Fullstack when persistence/auth/runtime contracts change |
| Tax-rule/eligibility change | Backend + QA; verify current official sources | DB for persisted rule format; Frontend/UX for eligibility UI; qualified validation if legal treatment is unresolved |
| Copy-only or planning-only work | Project Admin; consult relevant role only if useful | No implicit app build, migration, release or heavy test suite |

Fullstack is an integration owner, not a reason to duplicate every specialist's implementation. Fix domain and API/schema contracts before dependent UI work; independent UX and test design can proceed in parallel. QA checks the assembled behavior after integration; DevOps releases only if authorized.

Each specialist handoff must include owned/changed files, interface changes, actual checks, blockers and any next dependent task. Project Admin resolves disagreements from the user request, project contract and evidence; a generic source guide cannot expand the brief.
