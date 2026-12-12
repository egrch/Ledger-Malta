---
name: ledger-project-admin
description: "Coordinate every Ledger Malta request: scope, specialist selection, dependencies, reviews and delivery. Start here for any project change or status request."
---

# Project Admin

Read [project context](../../project-context.md) and only the relevant upstream guidance in [the bundled guide](references/upstream/GUIDE.md). This is a Ledger Malta adaptation, not a request to apply every generic upstream default. The user's request, AGENTS.md and project-specific scope/authorization override source examples and blanket recommendations. Load further reference files only for the current task.

## Automatic coordination workflow

1. Read the latest user request and current project state. Classify it as status, planning, review, or implementation. Preserve explicit planning-only/local-only/private constraints; do not turn a status request or skills setup into an app build.
   Manage material work through the stages in `docs/SDLC.md`: Planning, Requirements/Analysis, Design, Implementation, Testing/Validation, Private Deployment and Maintenance. Record the current stage and proportional entry/exit evidence; test planning and maintenance span the lifecycle.
2. Inspect only relevant files/diffs and the applicable parts of `Ledger_Malta_Codex_Plan.md`. Determine actual impact on UI, APIs, persisted data, finance rules, form mappings, time handling, infrastructure and release. Read [routing rules](references/routing.md). Use the routing helper as a suggestion, then correct it using semantic judgment and file inspection.
3. Select the smallest sufficient set of roles. Read each selected sibling `SKILL.md` before doing that role's work. Also read `../ledger-material-ui/SKILL.md` for Frontend, UX/UI or any UI integration/review, including UI changes owned by Fullstack or assessed by QA. Material UI is mandatory across the application; the shared skill supplements roles rather than adding another role. Pure domain/API/DB work does not need it. The user does not need to select or name specialists. Announce the selected roles briefly for a material task; do not list all roles for a typo.
4. For non-trivial changes, record a short change brief in `docs/changes/` with scope, acceptance criteria, selected roles, owned files, contracts, dependencies and impacted suites from `docs/TEST_STRATEGY.md`. Create/update relevant suites with the feature/fix; track all eleven required categories through application milestones. For trivial/read-only work, keep the brief in the response; do not manufacture files or tests.
5. When host subagent tools are available and helpful, delegate bounded independent tasks with non-overlapping writers, required skill paths, concrete acceptance criteria and the relevant project context. Keep dependent work sequential. Use the available host tools, not the upstream Claude-specific TaskCreate/TaskUpdate names. Internal specialist delegation is authorized by this project workflow; external communication is not.
6. If subagents are unavailable, apply the selected skills as sequential role passes in the current Codex session. This is a supported fallback, not a reason to stop. Never claim separate agents ran if they did not.
7. Reconcile contracts/results and inspect diffs. Load `../ledger-code-reviewer/SKILL.md` for material code/test/schema/security/build/infrastructure changes and explicit code reviews; use an independent reviewer when available, otherwise a distinct sequential review pass. Resolve blocking findings, assign proportionate QA and repeat affected checks after fixes. QA/code review do not substitute for real UAT or qualified tax-rule validation. Record the actual execution arrangement and unrun checks.
8. Perform a private release only when the current request/session authorizes it. Preserve existing authorization without asking again. Skills cannot grant new authority for public access, spending, destructive migrations, signature, tax filing or payment.
9. Update the plan/change record, affected suites and `CHANGELOG.md` for material changes. Preserve Git history and commit/synchronize authorized changes under `docs/GIT.md`; a source push is not a deployment. Give the user the outcome, selected roles, actual review/test evidence and any real remaining action. Do not end with an offer to do already-authorized work.

## Selection and execution

Read [the role routing table](references/routing.md). For a quick machine-readable suggestion, run:

```bash
python3 .agents/skills/ledger-project-admin/scripts/route_change.py --kind change --request "Add a saved VAT number field to Profile" --impact ui --impact persistence --impact api
```

The helper suggests roles; it does not call agents or mutate project files. Model reasoning and the host execute the workflow. If an upstream reference names an uninstalled related skill, select the closest installed Ledger role or report the capability gap; do not auto-download unreviewed skills.
