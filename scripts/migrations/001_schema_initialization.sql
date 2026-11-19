-- ============================================================
-- 001_schema_initialization.sql
-- Ledger Malta Per-User PostgreSQL Schema
-- First migration: Database setup, extensions, and ownership
-- ============================================================

-- =============================================================================
-- DEPRECATION NOTE
-- This file is for reference. For actual database deployment:
-- 1. Run bootstrap.sh with credentials from config/migrate.env.local
-- 2. Copy this script to the production server or use the deployed version
-- 3. Apply all migrations in order (001 through 011+)
-- =============================================================================

-- Enable required PostgreSQL extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Verify extension availability
DO $$
BEGIN
    -- Check that uuid-ossp is available and functional
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'uuid-ossp') THEN
        RAISE EXCEPTION 'Extension uuid-ossp not found. Please ensure PostgreSQL version >= 10.';
    END IF;

    -- Check that pgcrypto is available and functional
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pgcrypto') THEN
        RAISE EXCEPTION 'Extension pgcrypto not found. Please ensure PostgreSQL version >= 9.5.';
    END IF;
END $$;

-- =============================================================================
-- DATABASE OWNER SETUP
-- Single internal user maps to one schema under ledger_malta database
-- This establishes the authority for schema-level isolation
-- =============================================================================

-- Grant connect on ledger_malta database (adjust as per security policy)
GRANT CONNECT ON DATABASE ledger_malta TO postgres;

-- Create dedicated migration superuser role
CREATE ROLE migrate_user WITH LOGIN PASSWORD 'SecureMigrateP@ssw0rd_2026' CREATEDB;

-- Create internal user schema prefix for UUID mapping
DO $$
DECLARE
    user_uuid UUID;
    schema_name TEXT;
BEGIN
    -- In production, retrieve the user's UUID from their identity table (002_identity_tables.sql)
    -- For initial admin/demo setup, use a placeholder
    SELECT uuid_generate_v4() INTO user_uuid;
    
    -- Build schema name as ledger_malta_<user_id> for isolation
    schema_name := 'ledger_malta_' || user_uuid::TEXT;
    
    -- Create per-user schema with proper privileges
    EXECUTE FORMAT('CREATE SCHEMA %I', schema_name);
    
    -- Grant all privileges on the new schema to the internal user role
    -- This ensures complete isolation for that tenant
    EXECUTE FORMAT('GRANT ALL ON SCHEMA %I TO %L', schema_name, migrate_user);
    
    -- Record this mapping in a config table (for reference)
    INSERT INTO ledger_malta._system_config (user_id, schema_id, created_at)
    VALUES (uuid_generate_v4(), 'ledger_malta_' || user_uuid::TEXT, NOW());

END $$;

-- =============================================================================
-- DEFAULT OWNER AUTHORITY
-- For non-user accounts (admin/debug), establish default owner privileges
-- =============================================================================

GRANT ALL PRIVILEGES ON SCHEMA public TO migrate_user;

-- =============================================================================
-- VERIFICATION QUERIES
-- These queries should be run after schema initialization to verify setup
-- =============================================================================

-- List all extensions loaded by this migration
SELECT extname, extversion FROM pg_extension 
WHERE extname IN ('uuid-ossp', 'pgcrypto');

-- Verify UUID generation works
SELECT gen_random_uuid() AS test_uuid;

-- Verify password hashing works with pgcrypto
SELECT crypt('testpassword', '$2a$10$rK5gX6jH3mN8yP2oL7tC1qV9dM4zE6fG8hI0jK2lO3pQ5rS7uT9v') AS hashed_password;

-- =============================================================================
-- NEXT STEPS
-- After successful execution:
-- 1. Create identity/authentication tables (002_identity_tables.sql)
-- 2. Define balance sheet account hierarchy (003_balance_sheet_accounts.sql)
-- 3. Setup document/template storage with provenance tracking (004_documents_template_storage.sql)
-- 4. Configure audit logging for financial entries (005_audit_logging_setup.sql)
-- =============================================================================
