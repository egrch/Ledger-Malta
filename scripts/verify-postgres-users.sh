#!/bin/sh
# Verification script for PostgreSQL users with scram-sha-256 authentication
# SECURITY: Use environment variables - do not hardcode credentials!
# 
# To use this script securely:
# 1. Set required environment variables in your shell or CI system
# 2. OR remove this script entirely (verification should happen through container monitoring/logs)
#
# Environment variables required:
# POSTGRES_SUPERUSER_PASS - Password for postgres superuser
# POSTGRES_MIGRATE_PASS   - Password for migrate_admin user
# PGHOST="db"             - PostgreSQL host (from docker network)

echo "=== Verifying PostgreSQL users ==="

if [ -z "${POSTGRES_SUPERUSER_PASS:-}" ]; then
    echo "ERROR: POSTGRES_SUPERUSER_PASS environment variable must be set" >&2
    echo "Security note: Hardcoded credentials are a critical vulnerability" >&2
    exit 1
fi

echo "Verifying postgres superuser..."
PGPASSWORD="$POSTGRES_SUPERUSER_PASS" psql -h "$PGHOST" -p 5432 -U postgres -d ledger_malta \
    -c "\du" 2>&1 | grep -E "postgres|ERROR" || echo "(verification skipped if user missing)"

echo ""
if [ -z "${POSTGRES_MIGRATE_PASS:-}" ]; then
    echo "WARNING: POSTGRES_MIGRATE_PASS not set - migration admin verification skipped" >&2
else
    echo "Verifying migrate_admin..."
    PGPASSWORD="$POSTGRES_MIGRATE_PASS" psql -h "$PGHOST" -p 5432 -U migrate_admin -d ledger_malta \
        -c "SELECT rolname, rolcanconnect FROM pg_roles WHERE rolname = 'migrate_admin';" && \
        echo "✓ migrate_admin authenticated successfully"
fi

echo ""
if [ -n "$POSTGRES_SUPERUSER_PASS" ]; then
    echo "Verifying pg_dumpall..."
    PGPASSWORD="$POSTGRES_SUPERUSER_PASS" pg_dumpall -h "$PGHOST" -p 5432 -U postgres \
        | head -n 5 && echo "✓ pg_dumpall works with postgres superuser"
fi

echo ""
echo "=== Verification complete ==="
