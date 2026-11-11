# Role routing

Inspect the actual task and files; keywords alone are insufficient. Status and simple documentation requests may use Project Admin only. A selected QA role may recommend manual review rather than writing tests.

| Impact | Lead / required roles | Add when needed |
| --- | --- | --- |
| New layout, navigation or form flow | UX/UI + Frontend; QA for changed behavior | Backend for contract changes; DB for persistence; Fullstack for integration |
| Component/state/browser timezone bug | Frontend + QA | Backend for timestamps/API; UX/UI for interaction/design changes |
| API, calculation, ledger or PDF mapping | Backend + QA | Frontend if visible behavior changes; DB for stored format/migrations; Fullstack for a vertical feature |
| Schema, tenant isolation or data migration | DB Engineer + Backend + QA | Fullstack/Frontend for changed contracts; Infrastructure for connectivity |
| Feature crossing UI and API/data | Fullstack coordinates Frontend + Backend + QA | DB, UX/UI, Infrastructure or DevOps only when affected |
| CI/build/release/observability | DevOps + proportionate QA | Infrastructure for runtime/hosting/secret binding changes |
| Hosting, database connectivity, storage or recovery topology | Infrastructure + DevOps + QA | DB for migration/recovery; Backend for driver/runtime changes |
| Tax-rule/eligibility change | Backend + QA; verify current official sources | DB for persisted rule format; Frontend/UX for eligibility UI; qualified validation if legal treatment is unresolved |
| Copy-only or planning-only work | Project Admin; consult relevant role only if useful | No implicit app build, migration, release or heavy test suite |

Fullstack is an integration owner, not a reason to duplicate every specialist's implementation. Fix domain and API/schema contracts before dependent UI work; independent UX and test design can proceed in parallel. QA checks the assembled behavior after integration; DevOps releases only if authorized.

Each specialist handoff must include owned/changed files, interface changes, actual checks, blockers and any next dependent task. Project Admin resolves disagreements from the user request, project contract and evidence; a generic source guide cannot expand the brief.
