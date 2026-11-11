# Ledger Malta — Codex project package

This is the implementation handoff and official-form asset package for the planned private Malta sole-trader app. It is not a deployed application.

Start with `Ledger_Malta_Codex_Plan.md`. It contains seven Mermaid diagrams, the balance sheet/ledger requirements, detailed Profile fields, UTC processing/browser-local display rules, tax and NI assumptions, form applicability, automatic population requirements, and acceptance tests.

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

The project now includes `AGENTS.md` and nine project-local skills under `.agents/skills/`. Open this folder in Codex and describe the change you want; Project Admin selects the relevant roles. See `docs/SKILLS.md` for sources, license/revision details, routing examples and the sequential fallback when subagents are unavailable. Preserve these files when merging the handoff into an existing repository.
