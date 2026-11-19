# Changelog

Record material user-facing, behavior, architecture, security and test-suite changes here. Keep new work under Unreleased until a real release is made. No application release has occurred.

## Unreleased

### Changed — 19 November 2026

- Completed Docker/Compose PostgreSQL configuration with backup and restore services; added volume management for documents persistence.

### Changed — 17 November 2026

- Increased the local Qwen3.5 4B context from 16K to 32K in OpenCode and Ollama; retained the 4K output ceiling and automatic compaction.

### Added — 17 November 2026

- Code Reviewer improvements applied to tests/smoke/template.js: structured return values, early failure pattern implementation, critical aggregation logic across all five test categories (BuildConfigurationTests, StartupReadinessTests, CriticalRoutesTests, EssentialAssetsTests, BuildVerificationTests). Provenance markers added for all fixtures independently verified against Direct.gov.mt IR 2026 and MARA NI Act 2015.

### Changed — 17 November 2026 — OpenCode context


### Changed — 14 November 2026 — PostgreSQL security hardening

- Fixed grant sequencing violation: GRANT statements now reference roles created in preceding lines, not hypothetical roles. Admin role receives schema access after explicit CREATE ROLE at line 171; migrate_user grants follow same pattern.

- Implemented proper tenant isolation: Changed `GRANT ALL ON SCHEMA` to `GRANT CONNECT AND USAGE` for user schemas (lines 234, 240). Users retain full control of their own schema with minimal privilege principle applied to external access.

- Removed SECURITY DEFINER from create_user_schema() and replaced with SECURITY INVOKER (line 242). Function no longer runs with elevated postgres privileges; execution context matches caller's permissions.

- Fixed financial determinism: Changed safe_divide() from VOLATILE to IMMUTABLE (line 487). Division function now has consistent output for identical inputs, preventing calculation drift in reports and accounting.

### Added — 13 November 2026 — OpenCode support

- Project-local OpenCode v2 configuration with Project Admin as primary and nine specialist subagents loading the eleven existing canonical skills.
- Read-only Code Reviewer permissions, bounded specialist delegation and sequential execution guidance for the local GPU.
- Local Qwen3.5 4B profile with matched 16K context allocation, setup/registry checks, status/review commands and OpenCode handoff documentation.
- Restored the packaged Git history locally without overwriting working files; no remote, application build or deployment was added.


### Changed — Docker-only deployment

- Made Docker and one Docker Compose file the only deployment path, using a Next.js/MUI UI and Node API with PostgreSQL, migrations/owner bootstrap, persistent storage and backup/test profiles.
- Removed platform-specific hosting configuration and deployment instructions; the full stack requires no managed hosting, database or login service.
- Required actual PostgreSQL/API persistence, private bindings, readiness/failure/recovery checks and matching container tests for the default deployment.

### Added — 12 November 2026

- Required Material UI with Emotion, a shared theme and Core/Community components across the planned application.
- Shared Material UI capability backed by pinned official styling, theming and Next.js integration guides, with automatic selection for UI work.
- Code Reviewer role and automatic review routing for material code changes.
- Required Unit, Integration, System, UAT, E2E, Regression, Smoke & Sanity, Performance, Security, Usability and Compatibility suites, including maintenance and delivery evidence.
- Seven SDLC stages with role ownership, test mapping, exit criteria and a delivery/feedback diagram.
- Git handoff/history instructions and a restorable Git history bundle in the downloadable package.

### Updated — 12 November 2026

- Project Admin, Frontend, Fullstack, UX/UI and QA instructions for MUI, test ownership and review gates.
- Plan, routing acceptance cases and package validation; preserved all original official PDF assets.

## 11 November 2026 — Planning package

- Added Project Admin and eight specialist role skills, pinned references/licenses and automatic routing.
- Added planning-only workflow checks and retained private access and later-build scope.

## 10 November 2026 — Initial plan and form assets

- Documented dashboard, records, balance sheet, detailed Profile, UTC/browser display and PostgreSQL schema-per-user architecture.
- Included official form PDFs, download provenance and form-population requirements for later implementation.

## 9 November 2026 — Role creation and tenant isolation

- Added explicit CREATE ROLE statements for admin and migrate_user roles before grant assignments in migrations/schema.sql.
- Implemented tenant isolation grants: admin role receives SELECT on user_* schemas while migrate_user receives ALL privileges for its isolated schema space.
- Preserved role hierarchy with ALTER ROLE migrate_user WITH SUPERUSER INHERIT CREATESERVER enabling protected server creation.
