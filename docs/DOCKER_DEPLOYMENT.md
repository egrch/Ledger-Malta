# Docker and Docker Compose deployment

Docker and Docker Compose are the only deployment path. The later Codex build must deliver a complete self-hosted stack in one root `compose.yaml`. After documented one-time local configuration, start it with:

```bash
docker compose up --build -d
```

The expected local address is `http://localhost:3000`. This is a future build acceptance requirement: this planning package contains no application, runnable Compose stack or Dockerfile yet.

## Runtime and services

Use Next.js with React/TypeScript and Material UI on a production Node.js runtime. The application image serves both UI and authenticated same-origin API routes, including tax/NI calculations, ledger/report services and PDF draft generation. Use a normal server-side PostgreSQL driver over the Compose network; do not require a managed database, third-party login or hosting API to run the stack. Select compatible supported stable versions during implementation and commit the package lockfile and tested image tags/digests.

| Service | Purpose | Startup / persistence |
| --- | --- | --- |
| `db` | PostgreSQL, global user/schema registry and a separate schema per internal user UUID | Database healthcheck; named `postgres_data` volume; no published host database port |
| `migrate` | One-shot versioned migrations, role/schema provisioning and idempotent initial owner bootstrap | Wait for healthy DB; exit nonzero on failure; successful completion gates app startup; privileged client credentials stay outside app runtime |
| `app` | Built Material UI frontend, Node API/domain services and PDF generation | Wait for successful migration/bootstrap and healthy DB; run as non-root; health/readiness endpoints and a named `documents_data` volume for uploads/drafts |
| `backup` profile | On-demand consistent PostgreSQL and mutable document backups; documented restore tooling | Declared in the same Compose file; protected backup output mount; not an always-running service |
| `test` profile | Appropriate test jobs against isolated fictional-data environments | Declared in the same file; use a separate Compose project/volumes and never a real user's database |

Use one multi-stage Dockerfile with build dependencies available in the builder and only required production/runtime assets in the final image. Include unchanged official PDFs, their manifest/hashes, mappings and required PDF/font dependencies. Do not run a development server or bind-mount source code in the default deployment. Keep migrations available in the migration image/target, not only in build-time dependencies.

## Private access, secrets and time

- Bind the app to `127.0.0.1:3000:3000` by default. Keep PostgreSQL on the private Compose network. A local container stack is not permission to expose a public listener or open a cloud firewall.
- Use local server-verified owner authentication, hashed passwords and stable session secrets; disable open registration. Bootstrap an owner from protected local configuration before readiness; never ship a default password or print secrets. Later authorized additional users still use the tested server user-to-schema resolver.
- Supply secrets via protected host files and Compose secrets, granted only to services needing them. Commit templates/placeholders only. Exclude secrets, real data, backups and environment files from Git and Docker build contexts. The DB receives its own bootstrap secret and the migration job receives its authorized privileged client secret; keep both separate from the least-privilege app login. App runtime must not receive privileged DB credentials or be a PostgreSQL superuser.
- Deliver an example configuration and an idempotent local setup procedure/script for secrets and owner settings. Configuration is one-time; normal startup uses the single command above. Container recreation must not reset credentials, owner accounts or records.
- Use `TZ=UTC` for services and explicit UTC PostgreSQL/session settings. Preserve date-only values; format timestamp instants in the user's browser timezone.
- For remote private use, document an SSH tunnel or an existing private VPN. If an HTTPS gateway is needed, define it as an optional profile in this same Compose file, bind it to the approved private interface and use secure-cookie/TLS settings appropriate to that access mode. No public endpoint is authorized.

## Lifecycle and recovery

Database readiness must use a healthcheck and `depends_on` with `service_healthy`; app startup must wait for `migrate` with `service_completed_successfully`. Startup ordering does not replace runtime retry/reconnection or readiness checks. Migration/bootstrap failures must keep the app unavailable with useful non-secret logs, rather than silently switching to browser storage.

Normal `docker compose down` must retain named data volumes. Do not use `down -v` or destructive database reset in routine setup, upgrades or tests. Keep explicit fictional seed/reset operations idempotent and separate from every startup. Choose the PostgreSQL volume mount/PGDATA layout for the exact pinned image version and verify it through recreation/recovery tests.

Document status/logs, stop/start, backup/restore and upgrade/rollback commands using this one file. Back up the registry, all user schemas and matching mutable documents consistently, with restricted backup permissions and a tested restoration into an isolated environment. Keep source templates immutable in the image. Record schema compatibility and restore/recovery steps before upgrades; do not auto-run irreversible migrations without applicable authorization. No new Kubernetes, external queue/cache or paid service is required.

## Required build deliverables and checks

Deliver `compose.yaml`, the multi-stage Dockerfile, `.dockerignore`, configuration templates, local setup/owner-bootstrap procedure, migration commands, backup/restore tooling, healthchecks and container run/test documentation. These files must be implemented during the application build; this document is their contract.

Acceptance must prove:

1. Configuration validation and a clean Docker build pass with documented Docker Engine/Compose versions.
2. After one-time setup, `docker compose up --build -d` starts every required service without a second Compose override file or a managed service account.
3. Owner login, all eight routes, edits, reports and supported PDF drafts use actual PostgreSQL/API persistence by default; tenant authorization is tested with fictional users. Browser storage is only an explicitly selected demo adapter.
4. DB/migration/app readiness gates work; failed migrations or missing secrets fail visibly, and DB interruptions recover safely.
5. Edits and uploaded/draft files survive restart, recreation and ordinary down/up; a backup restores both database and documents correctly.
6. Only the approved loopback/private app interface is exposed; the DB has no host port, secrets are absent from images/logs/browser assets and unauthenticated requests cannot access records/files.
7. MUI SSR/hydration, UI interactions, UTC/browser-date behavior and applicable SDLC test gates pass in the built container environment.

Use `docs/TEST_STRATEGY.md` for all eleven suites and `docs/SDLC.md` for ownership/exit evidence. Planning-only changes cannot be reported as executed container or application tests.

## Official implementation references

- [Docker Compose model and multi-service configuration](https://docs.docker.com/compose/intro/compose-application-model/)
- [Dependency readiness and completion gates](https://docs.docker.com/compose/how-tos/startup-order/)
- [Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
- [Compose networking](https://docs.docker.com/compose/how-tos/networking/)
- [Production considerations](https://docs.docker.com/compose/how-tos/production/)
- [Next.js Node/Docker deployment](https://nextjs.org/docs/app/getting-started/deploying)
