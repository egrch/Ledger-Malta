# Material UI, testing, code review and Git handoff

User request: confirm current Material UI support and make the project skills/UI use it. Preserve the existing plan-for-later-Codex scope. The user also requested a role list with responsibilities in the final handoff.

Added scope: include eleven named test categories with creation/maintenance requirements; ensure the source is a Git project with a changelog; add an automatically selected Code Reviewer skill. The downloadable handoff includes restorable Git history without host-specific configuration/credentials.

## Scope and ownership

Project Admin owns integration, routing, the plan and evidence. Frontend/UX/UI define MUI components/theme usage; Fullstack covers runtime/provider boundaries; QA checks routing, metadata, links, unchanged assets and Git restore; Code Reviewer inspects actual source/tooling changes. Parent work uses sequential role passes, with separate read-only forward/review tests. No application, database or hosting implementation is needed for this update.

Add one shared `ledger-material-ui` capability for the ten roles, backed by pinned official MUI styling, theming and Next.js integration guidance. Make it mandatory for UI work through AGENTS.md, Admin and the relevant role wrappers. Update the UI component map, plan, source registry and package. Keep the original official PDFs unchanged.

## Acceptance criteria

- Material UI with Emotion and one shared theme/provider/baseline is required across all eight routes.
- Core/Community components are the default; commercial features need applicable approval.
- The actual Sites/Vinext runtime must pass MUI/Emotion SSR/hydration/build checks during implementation; a Next.js guide is not proof of compatibility.
- UI routing selects the shared MUI capability automatically; pure API/DB/finance cases remain scoped to their surfaces.
- Eleven skill folders validate; pinned source/license hashes and all eleven PDFs remain correct; plan/skill links resolve.
- The final handoff lists all ten roles and the shared capability with responsibilities.
- All eleven required test categories are in the plan and strategy, with suite maintenance/evidence ownership and no fabricated application test passes.
- Material code/test changes select Code Reviewer automatically; source history is preserved, changelog maintained and bundle restore verified in a disposable folder.

Actual validation and forward-test results are recorded in `docs/PACKAGE_VALIDATION.md` and `evals/`. This request does not build, browser-test or deploy the application.

SDLC clarification: organize the work by seven stages with early test planning, implementation evidence, validation, private-release checks and ongoing maintenance. Plan section 16 and `docs/SDLC.md` map every requested suite to this lifecycle. Parent document review confirmed the mapping; no application stage is claimed complete.
