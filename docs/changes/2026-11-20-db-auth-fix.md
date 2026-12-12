# Change Brief: PostgreSQL Authentication Fix

**Date:** 2026-11-20
**Owner:** Ledger Malta Project Admin
**Status:** In Progress

## Issue
PostgreSQL migration container fails with `FATAL: password authentication failed` because no `postgres` or `migrate_admin` users exist in the database. PostgreSQL was initialized without `-h POSTGRES_INITDB_PASSWORD`, so initdb didn't create proper authenticated users.

## Root Cause
- PostgreSQL 16-alpine requires explicit `-h POSTGRES_INITDB_PASSWORD` during initdb to create users with password encryption
- Only default `root` superuser exists (no scram-sha-256 credentials)
- TCP connections enforce scram-sha-256 via pg_hba.conf line 30

## Scope & Acceptance Criteria
- [ ] Create `postgres` superuser with scram-sha-256 authentication
- [ ] Create `migrate_admin` role with scram-sha-256 authentication  
- [ ] Migration container can authenticate and run bootstrap successfully
- [ ] pg_dumpall can connect as postgres for backups

## Files Modified
1. `scripts/bootstrap.sh` - Add user creation logic using PGPASSWORD or runserverprep
2. `docker-compose.yaml` - Ensure POSTGRES_INITDB_USER and explicit password for initdb

## Selected Roles
- **ledger-infrastructure** - Initialize PostgreSQL users with scram-sha-256 credentials
- **ledger-code-reviewer** - Required for infrastructure changes
- **QA (proportional)** - Verify migration can connect after user creation

## Dependencies
- Docker containers running: `db` and `migrate`
- PostgreSQL 16 installed in db container

## Testing Evidence
- Migration bootstrap must succeed with exit code 0
- User listing confirms `postgres` and `migrate_admin` exist with password set

## Next Steps
Run ledger-infrastructure to create users, then ledger-code-reviewer for infrastructure review.
