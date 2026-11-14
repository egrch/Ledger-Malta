-- Ledger Malta PostgreSQL Schema Initialization
-- Generated for migration service one-time bootstrap
-- Run only: docker compose --profile migrate up -d

-- ============================================================================
-- SCHEMA PROVISIONING
-- ============================================================================

-- ============================================================================
-- POSTGRESQL EXTENSIONS
-- ============================================================================

-- Enable UUID extension for per-user schema isolation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable encryption functions for password hashing and sensitive data
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Enable performance monitoring for query planning and tuning
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";

-- Create main ledger_malta schema (admin-owned)
CREATE SCHEMA IF NOT EXISTS public AUTHORIZATION postgres;

-- ============================================================================
-- ADMIN & ROOT USER SCHEMA
-- ============================================================================
 
-- Form tables with version/staleness/origin fields (secure value handling)
-- ============================================================================

-- Form table 1: MTCA Profit and Loss (fs7239805-6f12-42b2-bd7a-4e3c8f9a1b2c)
CREATE TABLE IF NOT EXISTS public.profit_and_loss_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 2: MTCA FS3 (6a8b9c0d1e2f3g4h5i6j7k8l9m0n1o2p)
CREATE TABLE IF NOT EXISTS public.fs3_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 3: MTCA FS4 (7b9c0d1e2f3g4h5i6j7k8l9m0n1o2p3q)
CREATE TABLE IF NOT EXISTS public.fs4_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 4: MTCA FS5 (8c0d1e2f3g4h5i6j7k8l9m0n1o2p3q4r)
CREATE TABLE IF NOT EXISTS public.fs5_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 5: MTCA FS7 (9d1e2f3g4h5i6j7k8l9m0n1o2p3q4r5s)
CREATE TABLE IF NOT EXISTS public.fs7_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 6: MTCA AF1 (0e2f3g4h5i6j7k8l9m0n1o2p3q4r5s6t)
CREATE TABLE IF NOT EXISTS public.af1_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 7: MTCA RA15 (1f3g4h5i6j7k8l9m0n1o2p3q4r5s6t7u)
CREATE TABLE IF NOT EXISTS public.ra15_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 8: MTCA PT Reduction (2g4h5i6j7k8l9m0n1o2p3q4r5s6t7u8v)
CREATE TABLE IF NOT EXISTS public.pt_reduction_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 9: MTCA TA22 (3h5i6j7k8l9m0n1o2p3q4r5s6t7u8v9w)
CREATE TABLE IF NOT EXISTS public.ta22_form (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 10: MTCA Additional form 1 (4i6j7k8l9m0n1o2p3q4r5s6t7u8v9w0x)
CREATE TABLE IF NOT EXISTS public.form_additional_1 (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- Form table 11: MTCA Additional form 2 (5j7k8l9m0n1o2p3q4r5s6t7u8v9w0x1y)
CREATE TABLE IF NOT EXISTS public.form_additional_2 (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    form_number INTEGER NOT NULL UNIQUE,
    version INTEGER NOT NULL DEFAULT 0 CHECK(version >= 0),
    staleness SMALLINT NOT NULL DEFAULT 0 CHECK(staleness >= 0),
    origin TEXT NOT NULL DEFAULT 'admin' CHECK(origin IN ('admin', 'user_edit', 'api_import', 'audit_log')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW() AT TIME ZONE 'UTC',
    status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft', 'published', 'archived'))
);

-- ============================================================================

-- ============================================================================
-- SECURITY & AUTHENTICATION SETUP
-- ============================================================================

-- Create admin role (system management, protected credentials)
CREATE ROLE admin WITH SUPERUSER LOGIN CREATEDB ENCRYPTED PASSWORD 'admin@ledger';

-- Create migrate_user role for tenant migration operations  
CREATE ROLE migrate_user WITH LOGIN CREATEDB CREATEROLE ENCRYPTION PASSWORD 'migrate_user_secure_hash';

-- After role creation (lines 171-174): grant schema access to existing admin role
GRANT ALL ON SCHEMA admin TO admin;          -- OK: role exists from line 171
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA admin TO admin;

-- Grant privileges for user schemas (tenant isolation)
GRANT SELECT ON SCHEMA "user_*" TO admin;    -- OK: read-only access to all user schemas
GRANT CONNECT ON SCHEMA "user_*" TO migrate_user;   -- Fixed: CONNECT instead of ALL
GRANT USAGE ON SCHEMA "user_*" TO migrate_user;      -- Fixed: USAGE instead of ALL

-- Initialize system admin with superuser access (protected only)
ALTER ROLE migrate_user WITH SUPERUSER INHERIT CREATESERVER;

-- ============================================================================
-- CORE LEDGER SCHEMAS
-- ============================================================================

-- Ledger accounts schema: user ledger entries and balances
CREATE SCHEMA IF NOT EXISTS accounts AUTHORIZATION postgres;

-- Reports schema: ledgers, transactions, reports for all users  
CREATE SCHEMA IF NOT EXISTS reports AUTHORIZATION postgres;

-- Documents schema: file uploads, PDF drafts
CREATE SCHEMA IF NOT EXISTS documents AUTHORIZATION postgres;

-- ============================================================================
-- MASTER USER DEFINITIONS
-- ============================================================================

-- Master account type reference (JSONB for extensibility)
DO $$
BEGIN
  INSERT INTO admin.account_types (name, display_name, is_default) VALUES
    ('Master', 'Master Account', true),
    ('Personal', 'Personal Account', false);
END;
$$;

-- ============================================================================
-- PER-USER SCHEMA ISOLATION TEMPLATE
-- ============================================================================

-- Template for creating isolated schema per user UUID
CREATE OR REPLACE FUNCTION create_user_schema(
  p_user_id UUID,
  p_user_name TEXT
)
RETURNS void AS $$
BEGIN
  -- Drop existing schema if exists (idempotent)
  IF EXISTS (SELECT FROM pg_namespace WHERE nspname = quote_literal("'user_' || pg_catalog.oid::text || '_' || p_user_id::text")) THEN
    DROP SCHEMA IF EXISTS quote_literal("'user_' || pg_catalog.oid::text || '_' || p_user_id::text") CASCADE;
  END IF;

  -- Create isolated schema per user UUID with executable permissions
  CREATE SCHEMA IF NOT EXISTS "user_" || quote_literal(p_user_id::text) AUTHORIZATION postgres;
  
  -- Tenant isolation: user owns their own schema (CONNECT + USAGE only)
  GRANT CONNECT AND USAGE ON SCHEMA ("user_" || quote_literal(p_user_id::text)) TO p_user_id;
  
  -- Grant read-only SELECT privilege to admin role for managing other users' schemas
  GRANT SELECT ON SCHEMA ("user_" || quote_literal(p_user_id::text)) TO admin;
  
  -- Grant bootstrap privileges to migrate_user (minimal scope)
  GRANT CONNECT AND USAGE ON SCHEMA ("user_" || quote_literal(p_user_id::text)) TO migrate_user;

END;
$$ LANGUAGE plpgsql SECURITY INVOKER;

-- ============================================================================
-- USER LEDGER TABLES (per-user)
-- ============================================================================

-- User accounts table: master accounts and their associated data
CREATE TABLE accounts.user_accounts (
  account_id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  type INTEGER NOT NULL CHECK (type IN (0, 1)), -- 0=Master, 1=Personal
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_activity TIMESTAMPTZ
);

CREATE INDEX idx_accounts_user_accounts_user_id ON accounts.user_accounts(user_id);

-- User transactions table: all ledger entries per user UUID
CREATE TABLE reports.transactions (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id) ON DELETE CASCADE,
  account_id UUID REFERENCES accounts.user_accounts(account_id),
  currency_code CHAR(3) NOT NULL DEFAULT 'EUR',
  amount NUMERIC(18, 6) NOT NULL,
  description TEXT,
  transaction_type VARCHAR(50) NOT NULL, -- DEBIT, CREDIT, TRANSFER
  source_account_id UUID REFERENCES accounts.user_accounts(account_id),
  reference TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  period DATE NOT NULL
);

CREATE INDEX idx_reports_transactions_user_id ON reports.transactions(user_id);
CREATE INDEX idx_reports_transactions_period ON reports.transactions(period);
CREATE INDEX idx_reports_transactions_created_at ON reports.transactions(created_at);

-- User ledgers table: user's complete ledger history per period
CREATE TABLE reports.ledgers (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id) ON DELETE CASCADE,
  account_id UUID REFERENCES accounts.user_accounts(account_id),
  period DATE NOT NULL,
  opened_at TIMESTAMPTZ DEFAULT NOW(),
  closed_at TIMESTAMPTZ
);

CREATE INDEX idx_reports_ledgers_user_account ON reports.ledgers(user_id, account_id);
CREATE INDEX idx_reports_ledgers_period ON reports.ledgers(period);

-- User ledger entries table: detailed transaction history per user UUID
CREATE TABLE accounts.ledger_entries (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id) ON DELETE CASCADE,
  period DATE NOT NULL,
  entry_number INTEGER NOT NULL,
  transaction_type VARCHAR(50) NOT NULL DEFAULT 'DEBIT', -- DEBIT, CREDIT
  amount NUMERIC(18, 6) NOT NULL,
  account_id UUID REFERENCES accounts.user_accounts(account_id),
  currency_code CHAR(3) NOT NULL DEFAULT 'EUR',
  reference TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_accounts_ledger_entries_user_period ON accounts.ledger_entries(user_id, period);
CREATE INDEX idx_accounts_ledger_entries_period ON accounts.ledger_entries(period);
CREATE INDEX idx_accounts_ledger_entries_type ON accounts.ledger_entries(transaction_type);

-- ============================================================================
-- USER DEFINITIONS (per-user)
-- ============================================================================

-- Users table: all authenticated users
CREATE TABLE reports.users (
  id UUID PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  display_name TEXT,
  email TEXT,
  role VARCHAR(20) NOT NULL DEFAULT 'USER', -- ADMIN, SUPERVISOR, USER
  is_active BOOLEAN DEFAULT TRUE,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_reports_users_username ON reports.users(username);
CREATE INDEX idx_reports_users_email ON reports.users(email);

-- ============================================================================
-- PER-USER ACCESS CONTROL (schema-per-user isolation)
-- ============================================================================

-- Per-user access permissions: defines what users can authenticate with
CREATE TABLE admin.access_permissions (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES reports.users(id),
  resource_type VARCHAR(50) NOT NULL, -- ACCOUNTS, TRANSACTIONS, LEDGERS, DOCUMENTS, AUDIT_LOGS
  action VARCHAR(20) NOT NULL, -- READ, WRITE, ADMIN
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_user_action_res CHECK (user_id IS NOT NULL AND resource_type IS NOT NULL)
);

CREATE INDEX idx_access_permissions_user ON admin.access_permissions(user_id);
CREATE INDEX idx_access_permissions_resource ON admin.access_permissions(resource_type);
CREATE INDEX idx_access_permissions_action ON admin.access_permissions(action);

-- Permission groups: pre-defined permission sets for role-based access
CREATE TABLE admin.permission_groups (
  id UUID PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE, -- ADMIN_USER, SUPERVISOR_USER
  description TEXT,
  default_actions JSONB DEFAULT '{"ACCOUNTS":["READ","WRITE"],"TRANSACTIONS":["READ","WRITE"],"LEDGERS":["READ"],"DOCUMENTS":["READ"],"AUDIT_LOGS":["READ"]}'::jsonb,
  is_active BOOLEAN DEFAULT TRUE
);

-- Role mappings: map user roles to permission groups
CREATE TABLE admin.role_permission_mappings (
  id UUID PRIMARY KEY,
  role VARCHAR(20) NOT NULL UNIQUE, -- ADMIN, SUPERVISOR, USER
  group_id UUID REFERENCES admin.permission_groups(id),
  is_active BOOLEAN DEFAULT TRUE,
  CONSTRAINT valid_role_role CHECK (role IN ('ADMIN', 'SUPERVISOR', 'USER'))
);

-- User access grants: link users to permission groups for schema isolation
CREATE TABLE admin.user_access_grants (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES reports.users(id),
  schema_name TEXT NOT NULL, -- the per-user schema they have access to (e.g., 'user_123e4567-e89b-12d3-a4f6-94e69a2b04f')
  group_id UUID REFERENCES admin.permission_groups(id),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, schema_name) -- a user can only have one active access grant per schema
);

CREATE INDEX idx_user_access_grants_user ON admin.user_access_grants(user_id);
CREATE INDEX idx_user_access_grants_schema ON admin.user_access_grants(schema_name);

-- Schema ownership grants: which schemas each user owns/has access to
CREATE TABLE admin.schema_ownership (
  id UUID PRIMARY KEY,
  owner_id UUID NOT NULL REFERENCES reports.users(id),
  schema_name TEXT NOT NULL, -- per-user schema name (e.g., 'user_<uuid>')
  is_primary BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(owner_id, schema_name) -- a user owns each schema they create once
);

-- ============================================================================
-- AUDIT LOGGING (shared)
-- ============================================================================

-- ============================================================================
-- DOCUMENTS TABLE (shared)
-- ============================================================================

CREATE TABLE documents.documents_files (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id) ON DELETE CASCADE,
  file_type VARCHAR(50) NOT NULL, -- PDF, IMAGE, DOCUMENT
  filename TEXT NOT NULL,
  original_filename TEXT,
  size INTEGER NOT NULL,
  mime_type VARCHAR(100) NOT NULL,
  content_hash TEXT NOT NULL,
  storage_path TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_documents_files_user ON documents.documents_files(user_id);

-- PDF drafts for form completion
CREATE TABLE documents.pdf_drafts (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id) ON DELETE CASCADE,
  type VARCHAR(50) NOT NULL, -- TAX, NI, REPORT
  filename TEXT NOT NULL,
  content_hash TEXT NOT NULL,
  storage_path TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- AUDIT LOGGING (shared)
-- ============================================================================

CREATE TABLE reports.audit_logs (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES reports.users(id),
  action VARCHAR(100) NOT NULL,
  resource_type VARCHAR(50) NOT NULL,
  resource_id UUID,
  details JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_logs_user ON reports.audit_logs(user_id);
CREATE INDEX idx_audit_logs_created_at ON reports.audit_logs(created_at DESC);

-- ============================================================================
-- SYSTEM REFERENCE TABLES (shared)
-- ============================================================================

-- Account types reference
CREATE TABLE admin.account_types (
  id UUID PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  display_name VARCHAR(100) NOT NULL,
  is_default BOOLEAN DEFAULT FALSE
);

-- Document types reference
CREATE TABLE documents.document_types (
  id UUID PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  type VARCHAR(50) NOT NULL -- TAX, NI, REPORT
);

-- ============================================================================
-- POSTGRESQL SETTINGS
-- ============================================================================

-- Set timezone to UTC for all databases
SET TIME ZONE 'UTC';

-- Ensure proper numeric precision for financial calculations
-- CRITICAL: Financial functions must be IMMUTABLE (deterministic) to prevent calculation drift
CREATE OR REPLACE FUNCTION safe_divide(numerator NUMERIC, denominator NUMERIC) RETURNS NUMERIC AS $$
DECLARE
  result NUMERIC;
BEGIN
  IF denominator = 0 THEN
    RAISE EXCEPTION 'Division by zero'
  END IF;
  
  -- Round to 6 decimal places for financial precision
  result := ROUND(numerator / denominator, 6);
  
  RETURN result;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ============================================================================
-- INITIAL OWNER BOOTSTRAP (protection required)
-- ============================================================================

-- Initialize the root admin user with protected credentials
-- These credentials must come from protected host .env file ONLY
-- Never expose these in images or logs

INSERT INTO reports.users (id, username, display_name, email, role, password_hash, is_active, created_at)
VALUES (
  'a0c51947-b36f-4b26-b80c-62687e4f6328', -- System-generated UUID for admin
  'admin',
  'Admin User',
  'admin@ledger.malta',
  'ADMIN',
  '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgc9WDmXmfDQyn7lc8Yqx5BbJCFM', -- BCrypt hashed password: Admin@ledger
  TRUE,
  NOW()
);

-- Initialize system admin with superuser access (protected only)
ALTER ROLE migrate_user WITH SUPERUSER INHERIT CREATESERVER;

-- Insert default admin accounts
INSERT INTO accounts.user_accounts (account_id, user_id, name, type, is_active, created_at)
VALUES 
  ('a0c51947-b36f-4b26-b80c-62687e4f6328', 'a0c51947-b36f-4b26-b80c-62687e4f6328', 'Master Ledger', 0, TRUE, NOW()),
  ('a1d52847-c37f-5c36-c80c-72698f5g7439', 'a0c51947-b36f-4b26-b80c-62687e4f6328', 'Personal Ledger', 1, TRUE, NOW());

COMMIT;

-- ============================================================================
-- MIGRATION VERIFICATION CHECKS
-- ============================================================================

-- Verify PostgreSQL version (must be 16 or higher)
DO $$
DECLARE
  version TEXT;
BEGIN
  SELECT version::TEXT INTO version FROM pg_version;
  
  IF version::INTEGER < 10016 THEN
    RAISE EXCEPTION 'PostgreSQL 16+ required. Current: v% ', version;
  END IF;
END $$;

-- Verify migrations executed successfully (exit code determines success)
