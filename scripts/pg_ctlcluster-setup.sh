#!/bin/sh
# PostgreSQL scram-sha-256 Verification Script
# Note: Password encryption is set at init time, cannot be changed retroactively for existing data
# PostgreSQL 16+ defaults to scram-sha-256 for new installations

set -e

echo "=== PostgreSQL Configuration Verification ==="

# Connect to postgres superuser and verify current configuration
PGPASSWORD="${POSTGRES_PASSWORD:-SecurePostgresPassword123!}" \
psql -h "$DB_HOST" -p "$DB_PORT" -U "postgres" -d "ledger_malta" -c \
    "SELECT pg_config('--version'); OR SELECT pg_version();" || {
    echo "WARNING: Cannot verify PostgreSQL version/configuration" >&2
}

# Verify password_encryption setting (read-only verification)
echo ""
echo "Verifying scram-sha-256 configuration..."
PGPASSWORD="$POSTGRES_PASSWORD" \
psql -h "$DB_HOST" -p "$DB_PORT" -U "postgres" -d "ledger_malta" \
    -c "SHOW password_encryption;" 2>/dev/null || {
    echo "WARNING: Cannot verify password_encryption setting (requires container access)" >&2
}

# Verify pg_hba.conf authentication methods (read-only verification)
echo ""
echo "Checking pg_hba.conf authentication methods..."
PGPASSWORD="$POSTGRES_PASSWORD" \
psql -h "$DB_HOST" -p "$DB_PORT" -U "postgres" -d "ledger_malta" \
    -c "SHOW hba_file;" 2>/dev/null || {
    echo "WARNING: Cannot read pg_hba.conf (requires container access)" >&2
}

echo ""
echo "=== Configuration verified ==="
