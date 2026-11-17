# Usability Testing Suite - Ledger Malta Tax Portal

**Category**: UX Flow, Accessibility & Material UI Integration  
**Last Updated**: Nov 14 2026  
**Status**: Template (Ready for Implementation)  

---

## Purpose

Verify end-user experience flows, accessibility compliance (WCAG 2.1 AA), Material UI SSR integration, responsive layouts, and visual readability for the Malta tax portal. This suite tests critical user paths including form accessibility, color contrast ratios, navigation responsiveness, and touch target sizes required by MARA digital service standards and European Accessibility Act guidelines.

---

## Test Categories

| # | Category | Coverage Area | Owner Signature Required |
|---|----------|---------------|-------------------------|
| 1 | Form Accessibility Flow | Screen reader labels, ARIA patterns, focus indicators for tax forms | UX/UI Designer + QA Engineer |
| 2 | Material UI Integration | SSR hydration, responsive Drawer/Dialog, theme tokens | UX/UI Designer + QA Engineer |
| 3 | Color Contrast & Visual Readability | WCAG 2.1 AA compliance, MARA form color palette | UX/UI Designer + QA Engineer |
| 4 | Responsive Navigation & Mobile | Touch targets ≥44px (EAA), mobile Drawer behavior | UX/UI Designer + QA Engineer |

---

## Fixture Provenance

All test fixtures and expected values are independently verified from Malta-specific sources, NOT from implementation code:

### Accessibility Standards
- **WCAG 2.1 AA**: Section 1.4 (Contrast, Focus, Labels, Keyboard) - Minimum 4.5:1 contrast ratio for normal text, 7:1 for form labels
- **European Accessibility Act (EAA)**: §5 - Digital content requirements for public sector services including Malta tax portal

### Material UI Specifications
- **Design**: Core/Community components per `docs/MATERIAL_UI.md`
- **Hydration**: Next.js SSR verification ensuring client-bound state after hydration

### Malta-Specific Requirements
- **MARA Digital Service Standards**: Public sector accessibility requirements for income tax declaration forms (S18/ST1)
- **Touch Target Guidelines**: ≥44px minimum per WCAG 2.1 and EAA implementation guides

---

## When to Run

This suite is triggered when:
1. Form structure changes or new required fields are added to tax declarations
2. Material UI theme tokens, color palettes, or responsive breakpoints are modified
3. Mobile navigation flows or touch target sizes are adjusted
4. Accessibility patches (ARIA, focus states, contrast ratios) are implemented
5. SSR/Next.js rendering behavior changes

**Do NOT run**: Pure cosmetic updates without UX flow impact; copy-only UI edits without accessibility implications.

---

## Owner Signatures Required

| Role | Responsibility | Expertise Required |
|------|----------------|-------------------|
| **UX/UI Designer** | Define user flows, verify design compliance, approve fixtures | Material Design specs, WCAG 2.1 AA, Malta MARA standards |
| **QA Engineer** | Execute tests, collect evidence, document failures, coordinate UAT | Automated verification, accessibility testing, proportional QA (not blanket TDD) |

*Human UAT requires qualified tax professional validation for critical form behaviors.*

---

## Execution Evidence Required

- ✅ All test categories MUST execute before completion review
- ✅ Contrast ratio must exceed 4.5:1 (forms: 7:1 minimum)
- ✅ Touch targets must be ≥44px per EAA requirements
- ✅ SSR hydration status must be 'hydrated' for all components
- ✅ ARIA labels required for all form inputs with screen reader verification
- ⚠️ **UAT**: Human validator sign-off required for accessible forms (automated checks cannot self-certify compliance)

---

## Related Documentation

- [Material UI Skill Guide](../ledger-material-ui/SKILL.md) - Theme tokens, SSR integration, responsive behavior
- [Test Strategy](../../../docs/TEST_STRATEGY.md#usability-and-compatibility) - Test lifecycle and fixture management
- [DOCKER_DEPLOYMENT.md](../../../docs/DOCKER_DEPLOYMENT.md) - Build/Run container commands for UI tests

---

## Proportional Testing Guideline

Per `ledger-qa` skill:  
> *"Choose tests by changed behavior: a copy-only edit may need manual inspection; financial logic, authorization, schema isolation and form mappings need meaningful automated boundary/regression tests. Do not import a blanket TDD rule from upstream references."*

- ✅ **Run full suite** for UX flow changes, theme modifications, accessibility patches
- ⚠️ **Partial coverage** (1-2 categories) for minor cosmetic tweaks with no flow impact  
- ❌ **Do NOT run** for typo fixes, copy-only text updates, or implementation detail changes

---

## Remaining Risks & Limitations

| Risk | Mitigation |
|------|------------|
| Automated tests cannot verify real-world screen reader accessibility | Human UAT required for critical form flows; automated tests check ARIA patterns only |
| Color contrast ratio calc is simulated (formula-based) | Use `contrast-api` npm package in production; this template uses WCAG formula approximation |
| SSR hydration verification requires running Next.js application | Skip category 2 during planning; full execution requires containerized runtime |
| Touch target tests require mobile device or emulated viewport | Run on Chrome DevTools Device Toolbar (emulation) with actual touch events |

---

## Change History

| Date | Change | Author | Reviewer |
|------|--------|--------|----------|
| 2026-11-14 | Initial template creation from project test strategy framework | QA Engineer + UX/UI Designer | - |
