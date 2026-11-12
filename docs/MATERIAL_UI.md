# Material UI contract

Updated 12 November 2026. The later application build must use **Material UI (`@mui/material`) with React/TypeScript and Emotion** across all eight routes. This package remains a plan, form assets and project skills; this update does not implement the application UI.

## Support, dependencies and licensing

[Official support](https://mui.com/material-ui/getting-started/support/) currently lists v9 as the stable continuously supported major and v7 as LTS for security issues/regressions. Recheck at implementation time. Target a supported stable major compatible with the actual React/runtime starter and lock resolved dependencies; avoid prereleases. Bundled official guides target v9.

Use `@mui/material`, `@emotion/react` and `@emotion/styled`; add `@mui/icons-material` if needed. Follow [official installation and peer dependencies](https://mui.com/material-ui/getting-started/installation/). Optional MUI X Community packages include `@mui/x-data-grid`, `@mui/x-charts` and `@mui/x-date-pickers`; select only needed components. Check licensing for the exact feature/package: Core/Community are MIT; [X Pro/Premium require commercial licensing](https://mui.com/x/introduction/licensing/). No paid package/template or new expenditure is authorized by this requirement.

Add dependencies during the future app build, not merely to update this plan. Custom domain components should compose MUI controls rather than introduce another component system.

## Components and behavior

| Surface | MUI components / contract |
| --- | --- |
| Application shell | AppBar, Toolbar, persistent desktop Drawer, temporary mobile Drawer, List/ListItemButton; selected route and accessible menu toggle |
| Dashboard | Grid/Stack, Card, Typography, year/scenario inputs; optional Community Charts with a readable data table |
| Expenses, Deductions and Invoices | Table or Community Data Grid, TextField, Select, FormControl, Dialog; validated editing, filters, save/loading/empty/error states |
| Balance Sheet | Semantic Table, date-only as-of/comparison inputs, drill-down Dialog; exact balance/reconciliation status |
| Tax & NI | Grouped FormControls, helper text, Tabs where useful, Alert/Chip for estimates and unvalidated assumptions |
| Tax Forms | Applicability form, Stepper if useful for review, missing/stale/override indicators, preview/export actions; PDF rendering remains a dedicated function |
| Profile & Account | Grouped personal, identity, contact, residency, business, family and NI fields; distinct identifier strings, conditional fields, inline errors and save feedback |
| Shared states | Skeleton/CircularProgress, Alert, Snackbar, accessible Dialog actions; errors/assumptions also expressed in text |

Create one typed theme with `createTheme`, root `ThemeProvider` and `CssBaseline`. Centralize readable typography, neutral backgrounds, indigo accents, amber review warnings, spacing, breakpoints, shape and defaults. Use tabular numerals/right alignment for amounts and small typed wrappers for repeated fields. Optional dark mode is not a new delivery requirement; if added, use supported color-scheme APIs and verify initial rendering.

Use `sx` for local styles, `styled()` for repeated wrappers and theme `components` for global defaults. Override documented stable slots/state classes narrowly. Keep calculations in shared domain services. Date adapters must round-trip date-only values without UTC conversion; timestamp instants display in the browser timezone under the existing time contract.

## Next.js/Node Docker integration gate

Use the required Next.js/Node production runtime in Docker. Consult [SSR guidance](https://mui.com/material-ui/guides/server-rendering/) and [Next.js integration](https://mui.com/material-ui/integrations/nextjs/) for Emotion cache, streaming and provider patterns, but verify them in the actual built app/router environment. Match `@mui/material-nextjs` imports to the installed supported Next.js/MUI major versions. Scope caches correctly for SSR requests and check CSS collection/order, client boundaries and hydration. The integration spike must include direct reload, client navigation and a production build. Record a real blocker if the starter cannot support the approach; do not silently replatform or publish publicly.

## Admin routing and acceptance

Project Admin loads `ledger-material-ui` whenever Frontend or UX/UI is selected, or UI integration/review is in scope. Frontend, UX/UI, Fullstack and QA share this contract rather than independently selecting a library. Pure API, DB or finance changes need no MUI guide unless their UI changes.

Acceptance for the later app build:

- All eight routes use the shared theme and component patterns; active navigation and mobile Drawer work.
- Editing/save/reload preserves fictional values, exact money semantics, distinct identifiers and date-only values.
- Keyboard navigation, Dialog/Drawer focus entry/return, labels, helper/error associations and chart alternatives work.
- Missing, loading, validation, failed-save and stale-draft states are visible; tax-rule assumptions remain explicit.
- Tables/forms remain usable on narrow screens and at increased text zoom.
- Direct server render and route navigation retain styles without general hydration warnings or timezone/color-scheme flashes.
- Compatible locked dependencies and a production build pass; any commercial feature is separately approved before use.

## Official guidance included

The shared skill includes styling, theming and Next.js integration guides from [mui/material-ui](https://github.com/mui/material-ui/tree/4c499c5a4c00dcece4ae60e5d33ec810def4f2ba/skills), pinned to `4c499c5a4c00dcece4ae60e5d33ec810def4f2ba`. Source bytes, original/renamed paths, SHA-256 hashes and the MIT license are retained. The wrapper applies this project's runtime, scope and finance/time contracts to that guidance.
