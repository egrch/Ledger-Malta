---
name: ledger-material-ui
description: "Apply required Material UI components, theme tokens, accessible forms and SSR styling to Ledger Malta UI work. Project Admin loads this shared capability for Frontend, UX/UI and UI QA."
---

# Material UI

Read [project context](../../project-context.md) and [the UI contract](../../../docs/MATERIAL_UI.md). This is a shared capability used by the ten project roles. Respect the current request's planning or implementation scope.

## Required UI foundation

- Use React/TypeScript with `@mui/material`, `@emotion/react` and `@emotion/styled` across all eight routes. Keep the required Next.js/Node Docker runtime; verify integration rather than replacing the framework to fit a source example.
- Use a supported stable MUI major compatible with the actual starter, then commit resolved dependencies in its lockfile. As checked on 12 November 2026, v9 is stable; recheck official support and peer dependencies at implementation time. Bundled official guidance targets v9; verify APIs against any other major.
- Use one shared `createTheme`, a root `ThemeProvider` and `CssBaseline`. Centralize palette, typography, spacing, shape, breakpoints and repeated component defaults/variants. Keep the restrained indigo finance design, amber assumptions and explicit save/error/missing/stale states.
- Compose MUI Drawer/AppBar/List navigation, standard inputs, Cards, Tables, Dialogs, Alerts and progress components. Reuse typed wrappers for financial/identity fields. Keep exact arithmetic and financial/date domain logic outside UI components.
- Default to MIT Core/Community packages; MUI X Community is optional. Pro/Premium components and commercial templates need applicable user approval for costs/licensing. Use a standard MUI Table when appropriate. Do not add paid features or another component system merely for styling.
- Preserve ID/TIN/VAT/NI strings, labels, helper/error text, keyboard focus, accessible dialog names and textual chart equivalents. Date pickers preserve date-only values; UTC instants use browser-local presentation. Formatting must never redefine stored values or accounting periods.

## Load relevant official references

Originals are pinned and hash-recorded in `skills_sources.lock.json`; the MIT license is bundled. Upstream `AGENTS.md` is retained as `FULL_GUIDE.md` and `SKILL.md` as `ENTRYPOINT_GUIDE.md`, preventing nested project instructions and duplicate active skills. Links in the unmodified entrypoints retain original names; use this index.

| Work | Read |
| --- | --- |
| Local styling, reusable components or slot/state overrides | [Official styling guide](references/upstream/material-ui-styling/FULL_GUIDE.md) |
| Theme tokens, defaults, color schemes or typed extensions | [Official theming guide](references/upstream/material-ui-theming/FULL_GUIDE.md) |
| SSR, streaming, route adapters, CSS order or hydration | [Official Next.js integration guide](references/upstream/material-ui-nextjs/FULL_GUIDE.md), validated against the actual Next.js/Node container runtime |

Use `sx` for local styles, `styled()` for reusable wrappers and theme `components` for app-wide defaults. Use documented stable slot/state selectors, never generated hashes or bare global state overrides. Follow current component APIs and scope customizations narrowly.

## Runtime integration and acceptance

For a UI build, verify MUI/Emotion peer dependencies, actual router/client boundaries and SSR cache approach first. Prevent SSR cache leakage between requests and collect initial CSS in the correct order. Match official Next.js provider/import paths to the installed supported versions and test the built container. Keep browser timezone and optional color-scheme initialization hydration-safe. Do not hide general hydration defects with blanket suppression.

Check dashboard, Profile, invoice and balance-sheet flows at mobile/desktop widths; keyboard menu/dialog focus and validation; accessible tables/chart alternatives; direct reload and client navigation without missing styles or hydration warnings. Run a production build when app source exists. A planning-only request changes contracts/skills and cannot be reported as a built or browser-tested UI.

Return decisions, files, actual checks and unresolved runtime/licensing constraints to Project Admin. Selecting this capability does not authorize deployment or public access.
