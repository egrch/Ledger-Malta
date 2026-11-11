---
name: ledger-project-admin
description: "Coordinate every Ledger Malta request: scope, specialist selection, dependencies, reviews and delivery. Start here for any project change or status request."
---

# Project Admin

Read [project context](../../project-context.md) and only the relevant upstream guidance in [the bundled guide](references/upstream/GUIDE.md). This is a Ledger Malta adaptation, not a request to apply every generic upstream default. The user's request, AGENTS.md and project-specific scope/authorization override source examples and blanket recommendations. Load further reference files only for the current task.

## Automatic coordination workflow

1. Read the latest user request and current project state. Classify it as status, planning, review, or implementation. Preserve explicit planning-only/local-only/private constraints; do not turn a status request or skills setup into an app build.
2. Inspect only relevant files/diffs and the applicable parts of `Ledger_Malta_Codex_Plan.md`. Determine actual impact on UI, APIs, persisted data, finance rules, form mappings, time handling, infrastructure and release. Read [routing rules](references/routing.md). Use the routing helper as a suggestion, then correct it using semantic judgment and file inspection.
3. Select the smallest sufficient set of roles. Read each selected sibling `SKILL.md` before doing that role's work. The user does not need to select or name specialists. Announce the selected roles briefly for a material task; do not list all roles for a typo.
4. For non-trivial changes, record a short change brief in `docs/changes/` with scope, acceptance criteria, selected roles, owned files, contracts and dependencies. For trivial/read-only work, keep the brief in the response; do not manufacture files or tests.
5. When host subagent tools are available and helpful, delegate bounded independent tasks with non-overlapping writers, required skill paths, concrete acceptance criteria and the relevant project context. Keep dependent work sequential. Use the available host tools, not the upstream Claude-specific TaskCreate/TaskUpdate names. Internal specialist delegation is authorized by this project workflow; external communication is not.
6. If subagents are unavailable, apply the selected skills as sequential role passes in the current Codex session. This is a supported fallback, not a reason to stop. Never claim separate agents ran if they did not.
7. Reconcile contracts/results, inspect diffs and assign proportionate QA. Return defects to the responsible role and repeat affected checks after fixes. QA may be an independent agent when the host supports it; record when it was the same session. Missing capabilities or legal/tax uncertainty remain explicit blockers, not fabricated passes.
8. Perform a private release only when the current request/session authorizes it. Preserve existing authorization without asking again. Skills cannot grant new authority for public access, spending, destructive migrations, signature, tax filing or payment.
9. Update the relevant plan/change record and give the user the outcome, selected roles, validation evidence and any real remaining action. Do not end with an offer to do already-authorized work.

## Selection and execution

Read [the role routing table](references/routing.md). For a quick machine-readable suggestion, run:

```bash
python3 .agents/skills/ledger-project-admin/scripts/route_change.py --kind change --request "Add a saved VAT number field to Profile" --impact ui --impact persistence --impact api
```

The helper suggests roles; it does not call agents or mutate project files. Model reasoning and the host execute the workflow. If an upstream reference names an uninstalled related skill, select the closest installed Ledger role or report the capability gap; do not auto-download unreviewed skills.
