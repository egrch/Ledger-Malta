#!/bin/sh
# PostgreSQL Migration Bootstrap Script
# Reads protected credentials from host .env file, never baked into image
# Creates per-user UUID schema, boots initial admin owner

set -e

echo "=== Ledger Malta Migration Bootstrap ==="
START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Read protected credentials from host environment (not from image)
DB_HOST="${POSTGRES_DB:-db}"
DB_PORT="${POSTGRES_PORT:-5432}"
INIT_DB_USER="${POSTGRES_INITDB_USER:-postgres}"
INIT_DB_PASS="${POSTGRES_INITDB_PASSWORD:-}"
MIGRATE_USER="${MIGRATE_USER:-migrate}"
MIGRATE_PASS="${MIGRATE_PASSWORD:-}"
DB_NAME="${DB_NAME:-ledger_malta}"

# Validate required credentials - fail visibly if missing
if [ -z "$MIGRATE_USER" ] || [ -z "$MIGRATE_PASS" ]; then
    echo "ERROR: Protected migrate credentials missing from host .env" >&2
    echo "Required: POSTGRES_INITDB_PASSWORD, POSTGRES_DB, POSTGRES_PORT" >&2
    exit 1
fi

echo "Database connection: ${DB_NAME}@${DB_HOST}:${DB_PORT}"

# Health check loop - wait for PostgreSQL to be ready
MAX_RETRIES=30
RETRY_INTERVAL=2
for i in $(seq 1 $MAX_RETRIES); do
    if PGPASSWORD="$MIGRATE_PASS" pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "$INIT_DB_USER" -d "$DB_NAME" &>/dev/null; then
        echo "PostgreSQL ready after ${i}s check (${RETRY_INTERVAL}s interval)"
        break
    fi
    if [ $i -eq $MAX_RETRIES ]; then
        echo "ERROR: PostgreSQL failed to start within timeout" >&2
        exit 1
    fi
    sleep "$RETRY_INTERVAL"
done

echo "=== Running migrations ==="

# Execute migrations and owner bootstrap (requires superuser)
PGPASSWORD="$MIGRATE_PASS" pg_dumpall -h "$DB_HOST" -p "$DB_PORT" -U "$INIT_DB_USER" --dbname="$DB_NAME" | \
    PGPASSWORD="$MIGRATE_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$INIT_DB_USER" \
    --database="$DB_NAME" < /app/migrations/schema.sql

if [ $? -eq 0 ]; then
    echo "=== Migration complete ==="
    echo "Completion: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "Duration: $(( $(date +%s) - $START_TIME )) seconds"
    exit 0
else
    echo "ERROR: Migration failed, aborting" >&2
    exit 1
fi
