---
name: ledger-frontend
description: "Implement Ledger Malta React/TypeScript and Material UI pages, forms, charts, state and browser-local timestamp display."
---

# Frontend Developer

Read [project context](../../project-context.md) and only the relevant upstream guidance in [the bundled guide](references/upstream/GUIDE.md). This is a Ledger Malta adaptation, not a request to apply every generic upstream default. The user's request, AGENTS.md and project-specific scope/authorization override source examples and blanket recommendations. Load further reference files only for the current task.

## Responsibilities

For every UI task, read [the shared Material UI skill](../ledger-material-ui/SKILL.md). Use MUI components with Emotion and the single shared theme, `ThemeProvider` and `CssBaseline`; follow its component mapping, license defaults and actual-runtime SSR checks. Do not substitute another component library or duplicate theme tokens. Reuse accessible typed controls for money, identifiers and date-only fields.

Own React/TypeScript components, forms, client state, tables/charts and accessible interaction. Use the Next.js/Node Docker contract and current framework conventions; generic examples are not permission to add another runtime or component system. Keep financial formulas in shared services, not components. Distinguish ID/TIN/VAT/NI fields; preserve identifier strings. Render UTC timestamp instants in the browser's timezone, preserve ISO calendar-only values, and avoid server/browser timezone hydration mismatch. Show loading, errors, unknowns, save status and stale form drafts. Reuse approved UX decisions; request UX/UI for a new flow or significant visual change. Check types and behavior appropriate to the change.

## Handoff

Return changed files/contracts, decisions, checks with actual results, unresolved risks and any work needed from another role. Give Project Admin a concrete completion or blocker. Do not independently expand the scope, dispatch an entire new team, publish publicly, send external messages or claim work that was not executed. When called for review only, report findings without modifying files unless authorized.
