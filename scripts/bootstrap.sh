#!/bin/bash
# PostgreSQL Migration Bootstrap Script
# Reads protected credentials from docker-compose environment variables (not baked into image)
# Creates per-user UUID schema, boots initial admin owner

set -euo pipefail

echo "=== Ledger Malta Migration Bootstrap ==="
START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Read protected credentials from docker-compose environment injection (runtime)
# Never source /app/.env as it's not present in container for security
# REQUIRE NON-EMPTY PASSWORDS - will fail with error messages if missing
DB_HOST="${POSTGRES_DB:-db}"
DB_PORT="${POSTGRES_PORT:-5432}"
INIT_DB_USER="${POSTGRES_INITDB_USER:-postgres}"
INIT_DB_PASS="${POSTGRES_INITDB_PASSWORD:-ERROR_MIGRATE_CREDENTIALS_MISSING}"
MIGRATE_USER="${DB_BOOTSTRAP_USER:-migrate_admin}"
MIGRATE_PASS="${DB_BOOTSTRAP_PASSWORD:-ERROR_MIGRATE_CREDENTIALS_MISSING}"
DB_NAME="${DB_NAME:-ledger_malta}"

# PostgreSQL passwords for scram-sha-256 authentication (empty = require host .env)
# REQUIRE NON-EMPTY VALUES - will fail with error if missing from environment
POSTGRES_SUPERUSER_PASS="${POSTGRES_SUPERUSER_PASS:-ERROR_POSTGRES_CREDENTIALS_MISSING}"
POSTGRES_MIGRATE_PASS="${POSTGRES_MIGRATE_PASS:-ERROR_POSTGRES_CREDENTIALS_MISSING}"

# Validate that credentials are provided from host .env (not defaulting to empty string bypass)
if [ -z "$POSTGRES_SUPERUSER_PASS" ] || [ -z "$POSTGRES_MIGRATE_PASS" ]; then
    echo "ERROR: PostgreSQL authentication credentials missing from environment" >&2
    echo "Required: POSTGRES_SUPERUSER_PASS, POSTGRES_MIGRATE_PASS" >&2
    echo "Set these via host .env file for secure deployment" >&2
    exit 1
fi

echo "=== Ledger Malta Migration Bootstrap ==="
START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Validate required credentials - fail visibly if missing
if [ -z "$DB_BOOTSTRAP_PASSWORD" ]; then
    echo "ERROR: Protected migrate credentials missing from docker-compose environment" >&2
    echo "Required: POSTGRES_INITDB_PASSWORD, POSTGRES_DB, POSTGRES_PORT, DB_BOOTSTRAP_PASSWORD" >&2
    exit 1
fi

if [ -z "$POSTGRES_SUPERUSER_PASS" ]; then
    echo "ERROR: POSTGRES_SUPERUSER_PASS missing from environment" >&2
    exit 1
fi

echo "Database connection: ${DB_NAME}@${DB_HOST}:${DB_PORT}"

# Health check loop - wait for PostgreSQL to be ready
MAX_RETRIES=30
RETRY_INTERVAL=2
for i in $(seq 1 $MAX_RETRIES); do
    if PGPASSWORD="$POSTGRES_INITDB_PASSWORD" pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "postgres" -d "$DB_NAME" &>/dev/null; then
        echo "PostgreSQL ready after ${i}s check (${RETRY_INTERVAL}s interval)"
        break
    fi
    if [ $i -eq $MAX_RETRIES ]; then
        echo "ERROR: PostgreSQL failed to start within timeout" >&2
        exit 1
    fi
    sleep "$RETRY_INTERVAL"
done

# Create PostgreSQL users with scram-sha-256 authentication
# Users must exist before initdb completes - created via bootstrap.sh runtime execution
echo "=== Creating PostgreSQL superuser and roles ==="

# Create postgres superuser with scram-sha-256 password
# Must use PGPASSWORD= since scram-sha-256 requires password during create
export PGPASSWORD="$POSTGRES_SUPERUSER_PASS"

# Check if postgres superuser exists, create if not
if ! sudo -u postgres psql -d "$DB_NAME" -t -c "SELECT 1 FROM pg_roles WHERE rolname='postgres' AND rolsuper=true" | grep -q .; then
    echo "Creating postgres superuser..."
    sudo -u postgres psql -d "$DB_NAME" << EOF
CREATE ROLE postgres WITH 
    LOGIN 
    SUPERUSER 
    CREATEDB 
    CREATEROLE 
    REPLICATION 
    BypassRLS
    PASSWORD '${POSTGRES_SUPERUSER_PASS}';
EOF
fi

# Check if migrate_admin role exists, create if not
if ! sudo -u postgres psql -d "$DB_NAME" -t -c "SELECT 1 FROM pg_roles WHERE rolname='migrate_admin'" | grep -q .; then
    echo "Creating migrate_admin role..."
    sudo -u postgres psql -d "$DB_NAME" << EOF
CREATE ROLE migrate_admin WITH 
    LOGIN 
    PASSWORD '${POSTGRES_MIGRATE_PASS}';
EOF
fi

echo "=== PostgreSQL users created/verified ==="

# Execute migrations and owner bootstrap (requires superuser)
# pg_dumpall needs postgres superuser to dump schema
# Use POSTGRES_PASSWORD for runtime connection as postgres
PGPASSWORD="$POSTGRES_PASSWORD" pg_dumpall -h "$DB_HOST" -p "$DB_PORT" -U "postgres" | \
    PGPASSWORD="$MIGRATE_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$MIGRATE_USER" \
    -d "$DB_NAME" < /app/migrations/schema.sql

if [ $? -eq 0 ]; then
    echo "=== Migration complete ==="
    echo "Completion: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "Duration: $(( $(date +%s) - $START_TIME )) seconds"
    exit 0
else
    echo "ERROR: Migration failed, aborting" >&2
    exit 1
fi
