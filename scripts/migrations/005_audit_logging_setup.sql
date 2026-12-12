-- Migration 005: Audit Logging Setup
-- Ledger Malta PostgreSQL - Financial Audit Trails & Compliance Logging
-- Date: 2026-11-17
-- Author: Ledger Malta Database Engineer

-- ============================================================
-- 1. AUDIT LOGGING EXTENSIONS & SETTINGS
-- ============================================================

-- Enable audit logging extensions (already in 001, but ensure availability)
ALTER DATABASE ledger_malta SET log_min_messages = 'warning';
ALTER DATABASE ledger_malta SET default_transaction_read_only = ON;

-- Create the global audit logging role if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'ledger_audit_role') THEN
        CREATE ROLE ledger_audit_role WITH LOGIN CREATEDB;
    END IF;
END $$;


-- ============================================================
-- 2. GLOBAL AUDIT LOG TABLES (shared across all user schemas)
-- ============================================================

-- Global audit log for system-wide events
CREATE TABLE IF NOT EXISTS global_audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    event_type TEXT NOT NULL CHECK (event_type IN ('system_init', 'schema_change', 'config_update', 'maintenance', 'error')),
    actor UUID NOT NULL REFERENCES auth_tokens(id) ON DELETE SET NULL,
    resource_type TEXT NOT NULL,
    resource_id UUID NOT NULL,
    operation TEXT NOT NULL CHECK (operation IN ('create', 'update', 'delete', 'audit')),
    description TEXT,
    metadata JSONB DEFAULT '{}',
    severity TEXT DEFAULT 'info' CHECK (severity IN ('info', 'warning', 'error', 'critical'))
);

-- Create index for efficient querying
CREATE INDEX IF NOT EXISTS idx_global_audit_log_timestamp ON global_audit_log(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_global_audit_log_actor ON global_audit_log(actor);
CREATE INDEX IF NOT EXISTS idx_global_audit_log_type ON global_audit_log(resource_type, resource_id);


-- ============================================================
-- 3. USER SCHEMA AUDIT LOG TABLES (per-user isolation)
-- ============================================================

-- Per-user audit log tables in each ledger_malta_<user_id> schema
CREATE TABLE IF NOT EXISTS audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    event_type TEXT NOT NULL CHECK (event_type IN ('financial_entry', 'reconciliation', 'form_submit', 
        'document_update', 'password_change', 'session_start',
        'balance_update', 'tax_calculation', 'bank_transaction')),
    actor UUID NOT NULL REFERENCES auth_tokens(id) ON DELETE SET NULL,
    entity_type TEXT NOT NULL CHECK (entity_type IN ('account', 'reconciliation', 'form', 'document', 
        'user', 'template', 'transaction')),
    entity_id UUID NOT NULL,
    operation TEXT NOT NULL CHECK (operation IN ('create', 'read', 'update', 'delete', 'sync', 'validate')),
    old_value JSONB DEFAULT NULL,
    new_value JSONB DEFAULT NULL,
    reason TEXT,
    metadata JSONB DEFAULT '{}',
    ip_address INET DEFAULT '127.0.0.1'::INET,
    user_agent TEXT DEFAULT ''
);

CREATE INDEX IF NOT EXISTS idx_audit_log_timestamp ON audit_log(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_audit_log_actor ON audit_log(actor);
CREATE INDEX IF NOT EXISTS idx_audit_log_entity ON audit_log(entity_type, entity_id);


-- ============================================================
-- 4. FINANCIAL AUDIT SPECIFIC LOGGING (balance sheet accounting)
-- ============================================================

-- Create financial_audit table in global/public schema (single instance shared across all users)
CREATE TABLE IF NOT EXISTS financial_audit (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    transaction_id UUID NOT NULL REFERENCES account_transactions(id),
    amount DECIMAL(19,2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'EUR',
    account_type TEXT NOT NULL CHECK (account_type IN ('cash', 'tax', 'profit_loss')),
    account_code VARCHAR(50),
    source_type TEXT NOT NULL CHECK (source_type IN ('manual_entry', 'bank_sync', 'reconciliation', 'tax_calculation')),
    source_id UUID REFERENCES reconciliations(id) ON DELETE SET NULL,
    related_user_uuid UUID REFERENCES auth_tokens(id) ON DELETE SET NULL,
    before_state JSONB DEFAULT '{}',
    after_state JSONB DEFAULT '{}',
    reason TEXT,
    notes TEXT,
    metadata JSONB DEFAULT '{}',
    created_by UUID NOT NULL REFERENCES auth_tokens(id),
    validated_by UUID REFERENCES auth_tokens(id) ON DELETE SET NULL
);

-- Indexes for audit trail queries
CREATE INDEX IF NOT EXISTS idx_financial_audit_timestamp 
    ON financial_audit(timestamp DESC, transaction_id);
CREATE INDEX IF NOT EXISTS idx_financial_audit_account_type 
    ON financial_audit(account_type, account_code);
CREATE INDEX IF NOT EXISTS idx_financial_audit_transaction 
    ON financial_audit(transaction_id);

-- GIN index for JSONB metadata searches
CREATE INDEX IF NOT EXISTS idx_financial_audit_metadata 
    ON financial_audit USING GIN (metadata);


-- ============================================================
-- 5. COMPLIANCE LOGGING (tax & reconciliation specific)
-- ============================================================

-- Create compliance_audit table in global/public schema (single instance shared across all users)
CREATE TABLE IF NOT EXISTS compliance_audit (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tax_period VARCHAR(10) NOT NULL CHECK (tax_period LIKE '%/%' || 'T01' || '%' || 'T31'),
    tax_year INTEGER NOT NULL,
    reconciliation_id UUID REFERENCES reconciliations(id),
    reconciliation_type TEXT NOT NULL CHECK (reconciliation_type IN ('cash', 'bank', 'account')),
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'failed')),
    amount_calculated DECIMAL(19,2),
    amount_expected DECIMAL(19,2),
    variance DECIMAL(19,2),
    discrepancy_reason TEXT,
    adjusted_by UUID REFERENCES reconciliations(id) ON DELETE SET NULL,
    tax_document_uuid UUID REFERENCES document_templates(id) ON DELETE SET NULL,
    validated_by UUID NOT NULL REFERENCES auth_tokens(id),
    validation_status TEXT DEFAULT 'pending' CHECK (validation_status IN ('pending', 'approved', 'rejected')),
    audit_trail JSONB DEFAULT '{}',
    metadata JSONB DEFAULT '{}'
);

CREATE INDEX IF NOT EXISTS idx_compliance_audit_timestamp 
    ON compliance_audit(timestamp DESC, tax_period);
CREATE INDEX IF NOT EXISTS idx_compliance_audit_reconciliation 
    ON compliance_audit(reconciliation_id, reconciliation_type);


-- ============================================================
-- 6. AUDIT LOGGING TRIGGERS (automatic logging)
-- ============================================================

DO $$
BEGIN
    -- Trigger to log financial account balance updates
    DROP TRIGGER IF EXISTS trigger_log_balance_change ON account_balances CASCADE;
    
    CREATE FUNCTION ledger_malta_audit_log() RETURNS TRIGGER AS $$
    DECLARE
        audit_type TEXT;
        amount_val DECIMAL(19,2);
    BEGIN
        -- Handle balance insert
        IF TG_OP = 'INSERT' THEN
            SELECT 'financial_entry' INTO audit_type FROM account_balances WHERE id = NEW.id;
            INSERT INTO financial_audit 
                (transaction_id, amount, currency, account_type, account_code, 
                 source_type, before_state, after_state, reason, created_by)
            VALUES (OLD.transaction_id, OLD.amount, COALESCE(OLD.currency, 'EUR'), 
                   OLD.account_type, OLD.account_code, 'balance_update', '{}', '{}',
                   'Balance recorded', NEW.created_by);
        -- Handle balance update
        ELSIF TG_OP = 'UPDATE' THEN
            SELECT 'balance_update' INTO audit_type FROM account_balances WHERE id = NEW.id;
            INSERT INTO financial_audit 
                (transaction_id, amount, currency, account_type, account_code, 
                 source_type, before_state, after_state, reason, created_by)
            VALUES (OLD.transaction_id, OLD.amount, COALESCE(OLD.currency, 'EUR'), 
                   OLD.account_type, OLD.account_code, 'balance_update',
                   '{"amount": ' || OLD.amount::TEXT || ', "currency": ' || 
                   QUOTIZE(JSON_BUILTIN_TO_JSON_STRING(OLD.currency), ',', '"') || '}',
                   '{}', 'Balance modified', NEW.created_by);
        END IF;
        
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;

    CREATE TRIGGER audit_balance_change 
        BEFORE INSERT OR UPDATE ON account_balances
        FOR EACH ROW EXECUTE FUNCTION ledger_malta_audit_log();

END $$;


-- ============================================================
-- 7. AUDIT LOGGING VIEWS (query optimization for compliance)
-- ============================================================

DO $$
BEGIN
    CREATE VIEW IF NOT EXISTS v_financial_transaction_history AS
    SELECT 
        a.id,
        a.timestamp,
        t.amount,
        t.currency,
        a.account_type,
        a.account_code,
        COALESCE(t.transaction_details->>'date', 'T01') AS date,
        COALESCE(t.transaction_details->>'notes', '') AS notes,
        f.actor,
        f.reason,
        f.metadata->>'operator' AS operator
    FROM financial_audit a
    JOIN account_transactions t ON a.transaction_id = t.id
    LEFT JOIN auth_tokens f ON a.created_by = f.id;

    CREATE VIEW IF NOT EXISTS v_reconciliation_status AS
    SELECT 
        c.id,
        c.timestamp,
        c.reconciliation_type,
        c.status,
        COALESCE(c.amount_calculated, 0) AS calculated_amount,
        COALESCE(c.amount_expected, 0) AS expected_amount,
        c.variance,
        c.discrepancy_reason,
        c.validated_by,
        c.validation_status,
        c.metadata->>'period' AS period,
        c.metadata->>'user_id' AS user_id
    FROM compliance_audit c;

END $$;


-- ============================================================
-- 8. AUDIT LOG CLEANUP POLICY (automatic retention)
-- ============================================================

DO $$
BEGIN
    -- Create function for audit log retention management
    DROP FUNCTION IF EXISTS ledger_malta_cleanup_old_audits() CASCADE;
    
    CREATE FUNCTION ledger_malta_cleanup_old_audits() RETURNS VOID AS $$
    DECLARE
        rows_affected INTEGER;
    BEGIN
        -- Remove audit logs older than 7 years (30,000 days) to save storage
        DELETE FROM global_audit_log WHERE timestamp < CURRENT_TIMESTAMP - INTERVAL '7 years';
        
        DELETE FROM financial_audit WHERE timestamp < CURRENT_TIMESTAMP - INTERVAL '7 years';
        
        DELETE FROM compliance_audit WHERE timestamp < CURRENT_TIMESTAMP - INTERVAL '7 years';
        
        GET DIAGNOSTICS rows_affected = ROW_COUNT;
        
        -- Log cleanup action for audit purposes
        INSERT INTO global_audit_log 
            (timestamp, event_type, operation, description, severity)
        VALUES (CURRENT_TIMESTAMP, 'maintenance', 'cleanup',
               format('Removed audit logs older than 7 years, affected %s rows', rows_affected), 'info');
    END;
    $$ LANGUAGE plpgsql;

    -- Schedule cleanup to run daily at 2 AM UTC (adjust as needed)
    CREATE TRIGGER ledger_malta_daily_cleanup
        EXECUTE FUNCTION ledger_malta_cleanup_old_audits()
        ON SCHEDULE EVERY '1 day';

END $$;


-- ============================================================
-- 9. AUDIT LOGGING PERMISSIONS & SECURITY
-- ============================================================

-- Grant access to audit logs only to authorized roles
GRANT SELECT ON global_audit_log TO ledger_audit_role;

-- Each user schema gets read-only access to their own audit logs (global tables are shared)
GRANT SELECT ON financial_audit TO authenticated_user;
GRANT SELECT ON compliance_audit TO authenticated_user;
REVOKE ALL ON financial_audit FROM PUBLIC;
REVOKE ALL ON compliance_audit FROM PUBLIC;


-- ============================================================
-- 10. VERIFICATION & TESTING QUERIES
-- ============================================================

CREATE FUNCTION ledger_malta_verify_audit_setup() RETURNS VOID AS $$
BEGIN
    -- Verify all audit tables were created
    SELECT CASE 
        WHEN (SELECT COUNT(*) FROM information_schema.tables 
             WHERE table_schema = 'public' AND table_name IN ('global_audit_log', 'financial_audit', 'compliance_audit')) = 3 THEN
            NULL  -- Success, no raise
        ELSE RAISE EXCEPTION 'Audit logging tables missing!';
    END;

    -- Verify audit indexes exist
    SELECT CASE 
        WHEN (SELECT COUNT(*) FROM pg_indexes 
             WHERE schemaname = 'public' AND indexname LIKE '%audit%') >= 5 THEN
            NULL
        ELSE RAISE EXCEPTION 'Audit indexes incomplete!';
    END;

END;
$$ LANGUAGE plpgsql;


-- ============================================================
-- END OF MIGRATION 005
-- ============================================================
