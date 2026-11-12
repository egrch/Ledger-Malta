# Package validation — 12 November 2026

- Eleven project skill folders pass metadata/name validation: ten roles plus shared Material UI. Checked project-owned Markdown links resolve.
- All 24 independent routing cases pass, including MUI selection, planning-only scope, Code Reviewer selection and test-suite changes. Pure API/DB/finance routes do not select MUI unless UI changes.
- Two earlier planning-only Admin scenarios are retained as historical evidence. A further read-only MUI/Profile/sidebar scenario loaded the shared capability and preserved scope; its helper over-selection led to the product-name/sidebar regression case and correction.
- An independent Code Reviewer pass found no blocking source/tooling defect. Its minor role-count wording finding was corrected. A new NI-rounding routing scenario selected Admin, Backend, Code Reviewer and QA, omitting MUI. Review scope and limits are in `evals/code_review_results.json`.
- All 94 recorded source/license hash checks and all eleven official PDF hashes match. No downloaded reference scripts were executed; originals remain unchanged reference assets.
- The plan has sixteen numbered sections and nine Mermaid diagrams; code fences are balanced. The eleven requested test categories are mapped across seven SDLC stages with ownership and maintenance requirements.
- `bash -n scripts/restore-git.sh` passes. Execution in a disposable two-commit Git fixture restored history, preserved working-file bytes and produced a clean status. A second invocation correctly refused an existing repository. The full-source history bundle is verified during final packaging.
- Git whitespace checks pass. Source changes are committed/synchronized privately; `CHANGELOG.md` records material updates. Source persistence does not deploy the application.
- Current access remains owner-only and no application deployment exists. No application, live database, actual form population, human UAT, browser UI test or tax submission was performed. MUI/Emotion/Sites compatibility and application test suites remain future implementation work.

Detailed metadata/check evidence is in `evals/material_ui_package_validation.json`, routing results in `evals/project_admin_routes_results.json`, and the testing/lifecycle contracts in `docs/TEST_STRATEGY.md` and `docs/SDLC.md`.
