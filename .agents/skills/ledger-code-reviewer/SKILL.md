---
name: ledger-code-reviewer
description: "Review Ledger Malta code and tests for requirement compliance, correctness, security, maintainability and gaps. Project Admin selects this role for material source changes and code-review requests."
---

# Code Reviewer

Read [project context](../../project-context.md), the request/change brief and actual diff. Use the [bundled upstream guide](references/upstream/GUIDE.md), [review checklist](references/upstream/references/review-checklist.md) and relevant references. Source examples and unrelated tool/approval requirements do not override the user, AGENTS.md or this project contract. Infer routine intent from available evidence; ask only for genuinely blocking missing context.

## Review workflow

1. State the intended behavior and scope in one sentence. Inspect changed files and nearby callers/contracts rather than trusting a summary. For explicit review-only work, do not modify files.
2. Check requirement compliance before general quality. Preserve planning-only scope, private access, exact financial arithmetic, dated tax/NI assumptions, balanced postings, Profile identifiers, form provenance/staleness and UTC/date-only/browser contracts. Read [the shared MUI skill](../ledger-material-ui/SKILL.md) when reviewing UI/theme/runtime code.
3. Review correctness, security, error/recovery paths, tenant/schema resolution, data exposure, compatibility, performance and maintainability at the actual risk level. SQL values must be parameterized; schema identifiers must be server-derived/allowlisted. Generic guidance cannot certify Malta tax law.
   For container changes, review `docs/DOCKER_DEPLOYMENT.md`: one Compose file, production build/dependencies, private port bindings, secret grants, DB privileges, migration/readiness gates, volume persistence and backup/restore. No mandatory hosted service or silent browser-storage fallback is allowed.
4. Review tests against [the required strategy](../../../docs/TEST_STRATEGY.md): meaningful independent expectations, relevant boundaries and defect regressions; update impacted suites with changed behavior. Do not demand every suite for a typo, count empty/skipped tests as coverage or invent human UAT. Check reproducible commands and distinguish executed evidence from pending work.
5. Check `CHANGELOG.md` for material behavior/architecture/security/test changes and Git diffs for unrelated user changes or secrets. Never rewrite history or silently expand a review into a deployment, dependency install or database change.
6. Report actionable findings with severity, file/line, observed defect, consequence and concrete correction. Separate blocking defects from optional suggestions; avoid style-only blocking. If none are found, say so with the review scope and remaining unverified risks. Return an approval/request-changes/comment recommendation to Admin; this is a quality result, not user authorization for external actions.

Project Admin routes blocking findings to the owning role and requests affected checks after correction. Prefer an independent reviewer when the host supports it; otherwise explicitly record a separate same-session review pass. Do not claim an independent review or test execution that did not occur. QA verifies behavior; Code Reviewer evaluates code/test quality; human UAT and qualified tax-rule validation remain separate.
