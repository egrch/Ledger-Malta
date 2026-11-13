# Ledger Malta project instructions

For every request concerning this project, first read `.agents/skills/ledger-project-admin/SKILL.md`, even when the user does not name a skill. Project Admin selects and reads the relevant specialist skills; users should request the change they want rather than choose team members.

Keep the active request's scope. This package currently contains planning, official form assets and project skills; adding skills or asking for status does not authorize an application build. Read `.agents/project-context.md` and the applicable plan sections for product constraints. User instructions take precedence over generic upstream examples.

Use the smallest sufficient specialist set. Delegate independent work only when supported and useful, with explicit file ownership and dependencies; otherwise use sequential role passes. Do not claim tools, agents, tests, a database or deployment ran when they did not. Proportional QA is required for behavioral changes; no automatic heavyweight testing for a typo.

Docker and Docker Compose are the only deployment path; follow `docs/DOCKER_DEPLOYMENT.md`. Preserve private owner access, data isolation, exact financial arithmetic, UTC timestamps/browser-local presentation and date-only accounting periods. Do not publish publicly, create unapproved costs, perform destructive data operations, sign forms, submit tax returns or make payments without applicable user authorization. Existing authorization persists; do not ask again for a reversible action already covered by the request.

Material UI (`@mui/material` with Emotion) is required for all application UI. For Frontend, UX/UI or any UI integration/review work, Project Admin must also load `.agents/skills/ledger-material-ui/SKILL.md`. It is a shared capability for the ten roles, not another role. Follow `docs/MATERIAL_UI.md`; use free Core/Community components by default and verify SSR integration in the built Next.js/Node container.

For material code, test, schema, security, build or infrastructure changes, Project Admin must load `.agents/skills/ledger-code-reviewer/SKILL.md` for a review before completion. Resolve blocking findings and run affected checks; pure status/copy/planning requests need no invented application review. Create and maintain the eleven test categories in `docs/TEST_STRATEGY.md` during the relevant implementation milestones, and update impacted suites with changes. Preserve Git history and update `CHANGELOG.md` for material changes; see `docs/GIT.md` for the source/history handoff.

Follow the seven SDLC stages and proportional exit criteria in `docs/SDLC.md`. Plan tests during requirements/design, create them with implementation and maintain them after release; the testing stage verifies the assembled evidence. Keep human UAT and qualified tax validation distinct from automated checks.

## Skill selection

| Role | Skill path |
| --- | --- |
| Project Admin | `.agents/skills/ledger-project-admin/SKILL.md` |
| DevOps Engineer | `.agents/skills/ledger-devops/SKILL.md` |
| Infrastructure Engineer | `.agents/skills/ledger-infrastructure/SKILL.md` |
| Frontend Developer | `.agents/skills/ledger-frontend/SKILL.md` |
| Backend Developer | `.agents/skills/ledger-backend/SKILL.md` |
| Fullstack Developer | `.agents/skills/ledger-fullstack/SKILL.md` |
| QA Engineer | `.agents/skills/ledger-qa/SKILL.md` |
| Database Engineer | `.agents/skills/ledger-db-engineer/SKILL.md` |
| UX/UI Designer | `.agents/skills/ledger-ux-ui/SKILL.md` |
| Code Reviewer | `.agents/skills/ledger-code-reviewer/SKILL.md` |
| Shared Material UI capability | `.agents/skills/ledger-material-ui/SKILL.md` |

Project Admin decides the route using `.agents/skills/ledger-project-admin/references/routing.md`. It owns integration, completion evidence and the user-facing result. Do not load every upstream guide automatically.

## OpenCode runtime

OpenCode v2 uses `opencode.json` and `.opencode/agents/`. The default primary agent is `ledger-project-admin`; the other nine role IDs are native subagents. Their prompts load the canonical `.agents/skills/` instructions. `ledger-material-ui` remains a shared skill, not an extra agent. Existing `agents/openai.yaml` files are Codex metadata and do not configure OpenCode.

Use the OpenCode `skill` tool with an exact Ledger skill ID (or read its `SKILL.md` directly if the tool is unavailable). Use the `subagent` tool for actual role delegation. Child agents apply their assigned specialist scope; they must not recursively restart Admin coordination. Prefer one child at a time on the local 6 GB GPU; use sequential role passes when delegation is unavailable. Do not claim parallel execution from loading several skills.

Read `docs/OPENCODE.md` for setup, model limits, commands and checks. OpenCode tooling runs on the host; Docker/Compose remains mandatory for the application runtime/deployment. A tooling smoke test does not authorize building the application.
