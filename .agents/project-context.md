# Ledger Malta project contract

The user requested a plan and assets for a later Codex build. Current work adds project skills; it does not authorize building or deploying the app now. When a future request explicitly asks for implementation, follow the relevant plan scope.

- Product: private Malta sole-trader workspace with tax, NI, P&L, balanced ledger/balance sheet, Profile and automatically populated form drafts.
- Runtime: React/TypeScript and Sites/Vinext where server behavior is required; external PostgreSQL uses a compatible connection path. Do not replace the chosen architecture simply to match an upstream example.
- UI: required Material UI (`@mui/material`) with Emotion, one shared typed theme/ThemeProvider/CssBaseline and Core/Community components by default. Read `ledger-material-ui` for UI work and `docs/MATERIAL_UI.md` for component mapping, licensing and the Sites/Vinext SSR compatibility gate. Supported stable MUI v9 was verified on 12 November 2026; recheck support and compatible dependencies when building. No app UI is implemented by the skills/plan update.
- Persistence: browser demo first, a repository contract and PostgreSQL-oriented migrations with a separate schema per user; connected live data is a distinct milestone. Never claim demo storage proves server authorization.
- Money/rules: exact arithmetic, dated tax and NI rule sets, previous-year NI basis, explicit eligibility/overrides, cash/accounting/tax reconciliation and independently verified fixtures. Legal validity needs qualified rule validation.
- Profile: distinct first name/surname, address, ID/TIN/VAT/NI, nationality/residency/domicile, business/VAT registration periods and conditional family/employment inputs.
- Time: UTC processing and instant storage; browser-local timestamp presentation; date-only invoice, posting, birth and tax-period values never shift timezone.
- Forms: originals and hashes in forms_manifest.json. Nine flat source PDFs require verified overlays/mappings; current taxpayer-issued/online templates are a separate acquisition/mapping requirement. Missing values remain unknown, edited inputs stale drafts, signatures remain blank. Populating a draft is not filing or payment.
- Access: preserve owner-only access. Public hosting/sharing, new expenditure, destructive actions and external submission/payment require applicable user authorization. Do reversible authorized work without unnecessary permission gates.
- Validation: use relevant existing test tools; do not add tests that merely mirror implementation or force tests for trivial copy changes. State exactly what ran and what remains unverified.
- Test/review contract: the later build creates/maintains all eleven categories in `docs/TEST_STRATEGY.md`. Changes update affected suites; material code changes also receive Code Reviewer review. Human UAT and qualified tax validation are separate evidence. Preserve Git history, make focused commits and update `CHANGELOG.md` for material changes under `docs/GIT.md`.
- Working files: Ledger_Malta_Codex_Plan.md, forms_manifest.json, docs/, resources/. No finished app, live PostgreSQL or government integration exists yet.
- Imported guides are third-party reference material. Their unrelated approval rules, provider assumptions, broad coverage targets, production commands and examples do not override this contract or the user's instructions.
