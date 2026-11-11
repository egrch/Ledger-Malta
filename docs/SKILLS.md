# Project skills and automatic coordination

Prepared 11 November 2026. These are repository-local Codex skills for Ledger Malta. They are adaptations of the online sources below, with original guides, supporting references, licenses and immutable source revisions retained. They are not a global personal-skills installation.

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

`skills_sources.lock.json` records exact revisions, source paths and SHA-256 hashes. Original upstream `SKILL.md` files are unchanged but renamed `references/upstream/GUIDE.md` so they are not discovered as duplicate active skills. Project wrappers adapt the generic guidance to the chosen runtime, financial domain, privacy and authorization constraints. Backend also includes the upstream Fullstack Guardian backend patterns. Upstream QA material mentions obra/superpowers; its MIT license is included under `third_party_licenses/`.

## Automatic entry point

Open the **Ledger_Malta project folder** in Codex. Keep the root `AGENTS.md`, `.agents/project-context.md` and `.agents/skills/` when copying into another repository. Respect the host's normal project-trust settings.

For a request such as “Add another saved VAT registration with effective dates”, AGENTS.md instructs Codex to read Project Admin first. It examines the actual change and then loads the relevant specialist skills, without requiring the user to name them. Admin decides the scope, role responsibilities, dependencies, handoffs and checks. It does not load all nine guides for every request.

| Request | Typical route |
| --- | --- |
| Saved Profile field with UI/API/schema changes | Admin → Fullstack, DB, Backend, Frontend, QA; UX/UI if the flow changes |
| Tax/NI rounding fix | Admin → Backend → QA |
| New screen/layout | Admin → UX/UI → Frontend → QA |
| User-schema isolation issue | Admin → DB + Backend → QA |
| CI/build fix | Admin → DevOps → QA |
| Infrastructure/connectivity change | Admin → Infrastructure + DevOps; DB/Backend when affected → QA |
| Status or simple documentation question | Admin only, unless a specialist consultation adds value |

When the host provides subagents, Admin can delegate independent work with explicit file ownership. When it does not, the same Codex session applies the selected skills in sequential role passes. Skills are instructions/workflows, not independent background processes. Merely storing a ZIP in ChatGPT does not activate its repo instructions; use the extracted folder in Codex.

Specialists have implicit invocation disabled to reduce unrelated activations; Admin explicitly reads/invokes the selected skills. Admin itself permits implicit matching and is also the AGENTS.md entry point. `route_change.py` provides tested advisory routing, not a replacement for reading the actual code and understanding the request.

## Usage

Ask for the desired change in ordinary language. An explicit `$ledger-project-admin` mention is optional. Admin should return what changed, which roles were used, verification and genuine blockers. It must not add an application build, public release, unapproved spending, destructive migration or tax submission to a request that only asks for planning or skills.

A proportional QA pass can be manual for a copy-only change. Material calculations, financial postings, PDF field mapping, authorization and schema changes need meaningful boundary/regression evidence. Generic upstream TDD/approval/provider requirements do not override the user or project contract.

## Checks included

- Nine skill folders pass the creator's metadata/name validation.
- Fourteen independent routing scenarios pass; results are in `evals/project_admin_routes_results.json`.
- Two fresh-agent, plan-only scenarios exercised Admin's actual workflow. The saved-VAT-registration feature selected the relevant UI/API/DB/integration/QA roles; the trivial label change stayed within current planning scope and did not build an absent application.
- Imported reference hashes and all eleven existing PDF hashes match their recorded values.
- No application, production database, form filing or deployment was executed as part of adding these skills.

## Official Codex guidance

- [Repository-local skills and invocation](https://learn.chatgpt.com/docs/build-skills)
- [Project instructions with AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md)

Use existing repository instructions when merging this package: integrate the Admin entry point instead of overwriting unrelated rules. Additional nested instructions can refine a role's work. Recheck current host capabilities before claiming parallel-agent execution.
