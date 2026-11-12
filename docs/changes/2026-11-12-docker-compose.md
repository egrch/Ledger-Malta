# Docker/Compose-only deployment contract

The user requested one Docker Compose file for the full app, then explicitly removed the previous hosting platform. Current scope remains a plan and assets for a later Codex build; no app or container execution is requested now.

SDLC stage: requirements/design. Project Admin owns scope/contracts; DevOps/Infrastructure define container startup, networking, secrets, persistence and recovery; Fullstack/Backend/DB align Node authentication/API and actual PostgreSQL; QA validates the plan, metadata, assets and routing; Code Reviewer checks source/contract changes. Independent review is read-only; the parent owns edits.

Acceptance:

- Docker and Docker Compose are the sole deployment path with one `compose.yaml`, a production Next.js/MUI/Node app/API, PostgreSQL and migration/owner bootstrap; backup/test profiles use the same file.
- After one-time setup, normal startup is `docker compose up --build -d`; local access defaults to loopback with owner authentication and no published DB port.
- Actual PostgreSQL/API persistence is required; browser demo is explicit and cannot hide DB failure.
- Secrets, least-privilege credentials, readiness, migration failures, durable volumes, backups/restoration, UTC/browser time and container test gates are specified.
- Remove platform-specific current configuration and instructions; preserve original official PDFs, imported source hashes, Git history/changelog and all eleven SDLC test categories.
- Validate affected routing, skill metadata, links/diagrams/section counts and package Git restoration; do not claim app/container tests ran.

Test impact for later implementation: integration, system, E2E, regression, smoke/sanity, security, performance, compatibility and UAT, with relevant unit/usability cases retained. Current execution evidence belongs in `evals/` and `docs/PACKAGE_VALIDATION.md`.

Independent review found no blocker. Parent resolved two minor documentation/cleanup findings and retained the distinction between plan validation and unexecuted application/container tests. All 28 routing cases, 11 skill metadata checks, 94 imported-source hash records and 11 official PDF hashes passed. Git bundle restoration is verified at packaging.
