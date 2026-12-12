# SDLC stages and quality gates

Project Admin manages work through these seven software development lifecycle stages. Every change is sized proportionally; a small maintenance fix can use a short brief and focused checks, while a new financial feature requires its relevant contracts, review and evidence. All eleven required test categories remain part of the lifecycle. This package specifies the process for later development; it does not claim an application stage is complete.

| Stage | Required output and roles | Testing and exit evidence |
| --- | --- | --- |
| 1. Planning | Admin defines the goal, scope, risks, milestones and owners; consult specialists only when needed | QA drafts suite inventory, risk priorities and environment/data needs; feasibility and acceptance approach recorded |
| 2. Requirements and analysis | Admin/UX/UI/Fullstack define observable behavior, supported tax circumstances and explicit assumptions; Backend/DB assess domain/data effects | UAT scenarios and expected outcomes, system/E2E journeys, security threats, usability tasks, performance budgets and compatibility matrix specified |
| 3. Design | UX/UI/Frontend use shared MUI components/theme; Backend/DB/Infrastructure define contracts, schema isolation and runtime boundaries | Review testability and independent fixtures; design unit/integration boundaries, negative security cases, date/rounding cases and MUI/SSR compatibility checks |
| 4. Implementation | Selected developers/DB/operations roles write scoped code, tests and docs; maintain Git commits/changelog; Code Reviewer inspects material diffs | Create/update unit/integration and defect-regression cases with features/fixes; run relevant checks and resolve blocking review findings |
| 5. Testing and validation | QA verifies the assembled behavior; responsible roles fix defects; actual user/reviewer records UAT | Run applicable unit, integration, system, UAT, E2E, regression, smoke/sanity, performance, security, usability and compatibility suites; record failed/skipped/unrun separately; legal tax validation remains distinct |
| 6. Private deployment | DevOps/Infrastructure release only within current user authorization and use the one-file Docker/Compose stack with loopback/private access and owner authentication | Build/release checks, safe smoke/access checks, backup/rollback readiness as applicable; confirm working private URL and actual audience; failures return to the owning role |
| 7. Maintenance | Admin triages fixes, changes to rules/templates/dependencies and feedback; select affected roles including Reviewer/QA | Add defect regressions, update impacted suites and fixtures, rerun affected security/performance/compatibility checks, maintain changelog/history and return new requirements through the lifecycle |

Testing starts with planning and requirements, grows with implementation and continues through maintenance. The testing stage validates the assembled release; it does not replace early test design or ongoing regression/security checks. UAT requires actual human evidence, not a generated approval. Tax-rule/legal review, private release authorization and any later public-release approval are separate decisions.

## Change brief and evidence

For a material change, record the current SDLC stage, entry evidence, selected roles, affected contracts/test suites and stage exit criteria. Move forward when the relevant evidence is real; preserve unresolved blockers explicitly. Code Reviewer evaluates source/test quality and QA evaluates behavior. Update tests, source documentation and `CHANGELOG.md` together. Small documentation/status work uses proportional inspection and cannot activate a build/deployment by itself.

Use `docs/TEST_STRATEGY.md` for suite coverage and maintenance, `docs/MATERIAL_UI.md` for UI requirements and `docs/GIT.md` for repository/history handoff. The default database-backed Compose mode and any optional browser demo are distinct; each stage must state which mode it validates. Use `docs/DOCKER_DEPLOYMENT.md` for startup, persistence, access and recovery acceptance.
