# Ledger Malta — project package for OpenCode and Codex

This is the implementation handoff and official-form asset package for the planned private Malta sole-trader app. It is not a deployed application.

Deployment is **Docker and Docker Compose only**. The later build must deliver one `compose.yaml` for the Next.js/Material UI app and Node API, PostgreSQL, migrations/owner bootstrap and backup/test profiles. After one-time local configuration, `docker compose up --build -d` starts the full stack at a loopback/private address. See `docs/DOCKER_DEPLOYMENT.md`. This plan does not yet include a runnable app, Dockerfile or Compose stack.

Start with `Ledger_Malta_Codex_Plan.md`. It contains ten Mermaid diagrams, balance sheet/ledger requirements, detailed Profile fields, UTC/browser display, tax/NI assumptions, form applicability/population, Material UI requirements, test suites and SDLC stages.

## Start with OpenCode

From this folder, run `bash scripts/setup-opencode.sh`, then `opencode`. Qwen3.5 4B must already be downloaded (`ollama pull qwen3.5:4b`). Setup reuses those weights in a local 16K profile and verifies OpenCode's agent/skill registries. Project Admin is the default primary agent, with nine specialist subagents and eleven shared/canonical skills. Start a new session so saved model/agent selections do not override the project defaults.

Use `/ledger-status` to inspect the implementation handoff before requesting a build. Describe implementation requests in ordinary language; Admin selects the relevant specialists. See [the OpenCode guide](docs/OPENCODE.md) for commands, verification, model limitations and troubleshooting. This setup does not build the application.

## Included

- Nine unmodified official MTCA form PDFs: P&L, Provisional Tax Reduction, AF1, RA15 MicroInvest, Responsible Spouse, FS3, FS4, FS5 and FS7.
- Two official reference guides: assessment 2026 / basis 2025 personal-return guide, and the provisional-tax/SSC guide. The latter contains historical examples and is not current rate authority.
- `forms_manifest.json`: source URLs, SHA-256 hashes, download times in UTC, paths, page counts and automation-readiness status.
- `docs/FORM_DOWNLOADS.md`: clickable official download and portal links.
- Per-form `field_inventory.json` and `text_anchors.json` for mapping work.

## Automatic filling requirement

All nine templates are flat PDFs: zero AcroForm fields and zero page widgets. Codex must implement verified coordinate overlays or tested fillable derivatives, populated from Profile and the reviewed accounts/calculation snapshot. Keep these original files unchanged. Mapping and visual validation are pending implementation; no form is currently populated or submitted.

Annual personal returns, issued PT1 advice, TA22 and VAT online forms need the current online fields or taxpayer-issued template. These are tracked separately in the manifest. A guide or obsolete legacy sample is not a current return. Preserve real references/barcodes; never invent them. Signatures, submission and payments are separate user actions.

## Using this package

Unzip it into the selected project or copy its `resources/`, `docs/` and manifest into an existing Ledger Malta repository. Ask Codex to implement the plan. Recheck effective-year rules and template versions before claiming form support. The PDF checksum must match its mapping version; source-data changes must mark populated drafts stale.

Run financial calculations and timestamp processing in UTC. Format timestamp instants in the browser's timezone; preserve date-only invoice, tax and accounting dates without shifts.


## Project Admin and specialist skills

The project includes `AGENTS.md`, ten role skills and the shared `ledger-material-ui` capability under `.agents/skills/` (eleven folders). Open this folder in Codex and describe the change you want; Project Admin selects the relevant roles and automatically loads MUI guidance for UI work. See `docs/SKILLS.md` for sources, license/revision details, routing and the sequential fallback when subagents are unavailable. Preserve these files when merging the handoff into an existing repository.

Material UI (`@mui/material` with Emotion) is required for the later application UI, with one shared theme and free Core/Community components by default. `docs/MATERIAL_UI.md` maps components to all eight routes and defines styling, accessibility and Next.js/Node container runtime checks. This package update does not build or deploy the application.

## Tests, reviews and Git

The plan requires all eleven test categories requested by the user, with coverage and maintenance in `docs/TEST_STRATEGY.md`. Project Admin automatically selects `ledger-code-reviewer` for material source changes; QA maintains the relevant suites/evidence. These requirements are for the later build; the tax application and its suites are not implemented yet.

`docs/SDLC.md` maps planning, requirements, design, implementation, testing, private deployment and maintenance to owners, tests and exit criteria. Project Admin applies this lifecycle proportionally to each change.

The maintained source is a committed Git project with `CHANGELOG.md`. The downloadable package includes `ledger-malta-history.bundle`; run `bash scripts/restore-git.sh` in a fresh extracted folder to restore `main` and history while preserving working files. Existing repositories keep their own history. See `docs/GIT.md`; configure a private remote when continuing development.
