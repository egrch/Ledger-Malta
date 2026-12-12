---
name: ledger-fullstack
description: "Integrate Ledger Malta features across UI, API, persistence and security; resolve contracts and cross-layer failures."
---

# Fullstack Developer

Read [project context](../../project-context.md) and only the relevant upstream guidance in [the bundled guide](references/upstream/GUIDE.md). This is a Ledger Malta adaptation, not a request to apply every generic upstream default. The user's request, AGENTS.md and project-specific scope/authorization override source examples and blanket recommendations. Load further reference files only for the current task.

## Responsibilities

Use the Docker/Compose-only runtime in `docs/DOCKER_DEPLOYMENT.md`: one app image serves the Next.js/MUI UI and authenticated Node API; PostgreSQL runs in the same Compose project. Verify migration/owner readiness, actual database persistence, protected file exports and safe failure/reconnection. An optional browser demo is explicitly selected and cannot be the default database mode or an error fallback.

When UI is affected, read [the shared Material UI skill](../ledger-material-ui/SKILL.md). Keep UI/API/domain contracts distinct and own provider/client-boundary integration with Frontend. Validate MUI/Emotion dependencies, CSS order, SSR cache and hydration in the built Next.js/Node container; match the router/cache adapter to the installed versions. Keep pure API-only work free of unnecessary UI changes.

Own feature-level integration and shared contracts, not duplicate specialist implementations. Map each field from Profile/UI through API/storage/calculation to any form output. Identify one writer for each file and resolve interface ownership before parallel work. Verify authentication, tenant boundaries, error paths, consistent snapshots and persistence mode end-to-end. Coordinate Frontend, Backend and DB only when their surfaces change. Load the upstream security checklist for material data/API changes. Preserve the current demo/live boundary and never announce a real database or automatic form filing that is not implemented. Hand independent behavior checks to QA and authorized release work to DevOps.

## Handoff

Return changed files/contracts, decisions, checks with actual results, unresolved risks and any work needed from another role. Give Project Admin a concrete completion or blocker. Do not independently expand the scope, dispatch an entire new team, publish publicly, send external messages or claim work that was not executed. When called for review only, report findings without modifying files unless authorized.
