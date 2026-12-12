# Project skills and automatic coordination

Updated 12 November 2026. These are ten repository-local role skills plus a shared Material UI capability for Ledger Malta (eleven skill folders). They adapt the online sources below, retaining original guides, supporting references, licenses and immutable source revisions. They are not a global personal-skills installation.

## Roles and online sources

| Role | Project skill | Pinned online source | License |
| --- | --- | --- | --- |
| Project Admin | `ledger-project-admin` | [task-coordination-strategies](https://github.com/wshobson/agents/blob/9c61ab243def98f72da12abd41cfcf5bcd91af9d/plugins/agent-teams/skills/task-coordination-strategies/SKILL.md) | MIT |
| DevOps Engineer | `ledger-devops` | [devops-engineer](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/devops-engineer/SKILL.md) | MIT |
| Infrastructure Engineer | `ledger-infrastructure` | [cloud-architect](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/cloud-architect/SKILL.md) | MIT |
| Frontend Developer | `ledger-frontend` | [react-expert](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/react-expert/SKILL.md) | MIT |
| Backend Developer | `ledger-backend` | [api-designer](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/api-designer/SKILL.md) | MIT |
| Fullstack Developer | `ledger-fullstack` | [fullstack-guardian](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/fullstack-guardian/SKILL.md) | MIT |
| QA Engineer | `ledger-qa` | [test-master](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/test-master/SKILL.md) | MIT |
| Database Engineer | `ledger-db-engineer` | [postgres-pro](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/postgres-pro/SKILL.md) | MIT |
| UX/UI Designer | `ledger-ux-ui` | [frontend-design](https://github.com/anthropics/skills/blob/2c5958ecac7cee2b583967a2c4981d0f4a75c579/skills/frontend-design/SKILL.md) | Apache-2.0 |
| Code Reviewer | `ledger-code-reviewer` | [code-reviewer](https://github.com/Jeffallan/claude-skills/blob/078a25cc5bfd8011459be7b91d004e900c1d02d3/skills/code-reviewer/SKILL.md) | MIT |
| Shared Material UI capability | `ledger-material-ui` | Official [styling](https://github.com/mui/material-ui/blob/4c499c5a4c00dcece4ae60e5d33ec810def4f2ba/skills/material-ui-styling/AGENTS.md), [theming](https://github.com/mui/material-ui/blob/4c499c5a4c00dcece4ae60e5d33ec810def4f2ba/skills/material-ui-theming/AGENTS.md) and [Next.js integration](https://github.com/mui/material-ui/blob/4c499c5a4c00dcece4ae60e5d33ec810def4f2ba/skills/material-ui-nextjs/AGENTS.md) | MIT |

`skills_sources.lock.json` records exact revisions, source paths and SHA-256 hashes. Original upstream `SKILL.md` files are unchanged but renamed `references/upstream/GUIDE.md` so they are not discovered as duplicate active skills. Project wrappers adapt the generic guidance to the chosen runtime, financial domain, privacy and authorization constraints. Backend also includes the upstream Fullstack Guardian backend patterns. Upstream QA material mentions obra/superpowers; its MIT license is included under `third_party_licenses/`.

For the official MUI sources, upstream `AGENTS.md` is retained as `FULL_GUIDE.md` and `SKILL.md` as `ENTRYPOINT_GUIDE.md`; the wrapper indexes the renamed paths. They remain reference material instead of becoming nested project instructions. Material UI is required for application UI, with free Core/Community components by default. See `docs/MATERIAL_UI.md` for component mapping, official support/installation links, licensing and actual Next.js/Node container integration checks. Imported guides target v9; recheck APIs when choosing another major.

## OpenCode compatibility

OpenCode v2 discovers the existing `.agents/skills/<id>/SKILL.md` files directly. Do not duplicate the skills under `.opencode/skills`, which would create two sources to maintain. The ten `.opencode/agents/ledger-*.md` files are native agent profiles that load these canonical skills; the shared MUI capability remains a skill. `opencode.json` selects Project Admin as primary and the local model for new sessions.

The `agents/openai.yaml` implicit-invocation policies and `$skill-name` syntax below describe Codex. OpenCode does not use that YAML: it advertises the described skills, loads them with its `skill` tool, and supports explicit `@ledger-project-admin` skill mentions. Its native agent permission rules control delegation. See [OPENCODE.md](OPENCODE.md) for the verified workflow and inherited model behavior.

## Automatic entry point

Open the **Ledger_Malta project folder** in Codex. Keep the root `AGENTS.md`, `.agents/project-context.md` and `.agents/skills/` when copying into another repository. Respect the host's normal project-trust settings.

For a request such as “Add another saved VAT registration with effective dates”, AGENTS.md instructs Codex to read Project Admin first. It examines the change and loads relevant specialist skills without requiring the user to name them. Admin decides scope, role responsibilities, dependencies, handoffs and checks. It also loads `ledger-material-ui` whenever Frontend/UX/UI or a UI integration/review is involved. Pure API/DB/finance work omits that guidance unless UI changes. It does not load every guide for every request.

| Request | Typical route |
| --- | --- |
| Saved Profile field with UI/API/schema changes | Admin → Fullstack, DB, Backend, Frontend, QA + shared MUI; UX/UI if the flow changes |
| Tax/NI rounding fix | Admin → Backend → QA |
| New screen/layout | Admin → UX/UI → Frontend → QA, using shared MUI guidance |
| MUI styling/theme/runtime integration | Admin → Frontend + shared MUI → QA; UX/UI or Fullstack when affected |
| User-schema isolation issue | Admin → DB + Backend → QA |
| CI/build fix | Admin → DevOps → QA |
| Infrastructure/connectivity change | Admin → Infrastructure + DevOps; DB/Backend when affected → QA |
| Status or simple documentation question | Admin only, unless a specialist consultation adds value |

Admin selects Code Reviewer for material code/test/schema/security/build/infrastructure changes and explicit code reviews. Review checks requirements, defects, security, maintainability and meaningful test coverage; QA verifies behavior and keeps all eleven categories in `docs/TEST_STRATEGY.md` current. A pure plan/status/copy request does not trigger a fictional application review. Update `CHANGELOG.md` for material changes and preserve Git history under `docs/GIT.md`.

When the host provides subagents, Admin can delegate independent work with explicit file ownership. When it does not, the same Codex session applies the selected skills in sequential role passes. Skills are instructions/workflows, not independent background processes. Merely storing a ZIP in ChatGPT does not activate its repo instructions; use the extracted folder in Codex.

Specialists have implicit invocation disabled to reduce unrelated activations; Admin explicitly reads/invokes the selected skills. Admin itself permits implicit matching and is also the AGENTS.md entry point. `route_change.py` provides tested advisory routing, not a replacement for reading the actual code and understanding the request.

## Usage

Ask for the desired change in ordinary language. An explicit `$ledger-project-admin` mention is optional. Admin should return what changed, which roles were used, verification and genuine blockers. It must not add an application build, public release, unapproved spending, destructive migration or tax submission to a request that only asks for planning or skills.

A proportional QA pass can be manual for a copy-only change. Material calculations, financial postings, PDF field mapping, authorization and schema changes need meaningful boundary/regression evidence. Generic upstream TDD/approval/provider requirements do not override the user or project contract.

## Checks included

- Eleven skill folders are covered by metadata/name validation.
- Twenty-eight independent routing scenarios cover automatic MUI selection, UI planning scope and unaffected API/DB/finance routes; run `PYTHONDONTWRITEBYTECODE=1 python3 evals/run_project_admin_routes.py`. Results are in `evals/project_admin_routes_results.json`.
- Earlier planning-only workflow/review evidence remains in Git history. Current Docker/Compose contract and routing evidence is recorded in `evals/` and `docs/PACKAGE_VALIDATION.md`.
- An independent Code Reviewer pass found no blocking defect; its minor role-count finding was corrected. Its NI-rounding forward scenario selected Backend, Code Reviewer and QA without MUI.
- Imported reference hashes and all eleven existing PDF hashes match their recorded values.
- No application, production database, form filing or deployment was executed as part of adding these skills.

## Official Codex guidance

- [Repository-local skills and invocation](https://learn.chatgpt.com/docs/build-skills)
- [Project instructions with AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md)

Use existing repository instructions when merging this package: integrate the Admin entry point instead of overwriting unrelated rules. Additional nested instructions can refine a role's work. Recheck current host capabilities before claiming parallel-agent execution.

## Deployment contract

Docker and Docker Compose are the only deployment path. Admin routes Compose/topology work to DevOps and Infrastructure, with DB/Backend/Fullstack for actual persistence/auth/runtime impact, Reviewer for material source changes and QA for relevant evidence. Follow `docs/DOCKER_DEPLOYMENT.md`; the default stack uses actual PostgreSQL and local owner authentication.
