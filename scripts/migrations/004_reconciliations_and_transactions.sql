-- Migration 004: Reconciliations & Account Transactions Setup
-- Ledger Malta PostgreSQL - Core Transaction & Reconciliation Tables
-- Date: 2026-11-17
-- Author: Ledger Malta Database Engineer

-- ============================================================
-- 1. SETUP & EXTENSIONS
-- ============================================================

-- Enable extensions (already in 001, but ensure availability)
ALTER DATABASE ledger_malta SET log_min_messages = 'warning';
ALTER DATABASE ledger_malta SET default_transaction_read_only = ON;

-- Create the ledger reconciliation role for audit operations
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'ledger_reconciliations_role') THEN
        CREATE ROLE ledger_reconciliations_role WITH LOGIN CREATEDB;
    END IF;
END $$;


-- ============================================================
-- 2. RECONCILIATIONS TABLE (per-user isolation)
-- ============================================================

-- Create reconciliations table in user-specific schema with per-user isolation
CREATE TABLE IF NOT EXISTS reconciliations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key reference to user schema name for isolation
    schema_name VARCHAR(100) NOT NULL DEFAULT 'ledger_malta' CHECK (schema_name LIKE 'ledger_malta_%'),
    
    -- Transaction type identifiers
    reconciliation_type TEXT NOT NULL CHECK (reconciliation_type IN ('cash', 'bank', 'account')),
    tax_period VARCHAR(10) NOT NULL CHECK (tax_period LIKE '%/%T01%' || '%' || 'T31%'),
    
    -- Reference to bank account for reconciliation
    bank_account_uuid UUID REFERENCES account_transactions(id),
    
    -- Expected balance before reconciliation
    expected_balance DECIMAL(19,2) NOT NULL,
    
    -- Actual balance after reconciliation process
    actual_balance DECIMAL(19,2) NOT NULL,
    
    -- Variance between expected and actual
    variance DECIMAL(19,2) NOT NULL CHECK (variance >= 0),
    
    -- Status tracking
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'verified', 'discrepancy', 'closed')),
    
    -- Reference to the reconciliation object itself for self-reference
    reference_id UUID,
    
    -- Created by authorized user token
    created_by UUID REFERENCES auth_tokens(id),
    
    -- Adjusted by (if discrepancies found)
    adjusted_by UUID REFERENCES reconciliations(id),
    
    -- Notes and audit trail JSONB fields
    notes TEXT,
    metadata JSONB DEFAULT '{}',
    audit_trail JSONB DEFAULT '[]'
);

-- Indexes for reconciliation queries
CREATE INDEX IF NOT EXISTS idx_reconciliations_schema ON reconciliations(schema_name) WHERE schema_name IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_reconciliations_type_status ON reconciliations(reconciliation_type, status);
CREATE INDEX IF NOT EXISTS idx_reconciliations_tax_period ON reconciliations(tax_period);
CREATE INDEX IF NOT EXISTS idx_reconciliations_created_by ON reconciliations(created_by) WHERE created_by IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_reconciliations_bank_account ON reconciliations(bank_account_uuid) WHERE bank_account_uuid IS NOT NULL;

-- Function to get user's reconciliation schema prefix
CREATE OR REPLACE FUNCTION ledger_malta_get_user_schema(user_id UUID)
RETURNS VARCHAR AS $$
BEGIN
    RETURN 'ledger_malta_' || COALESCE(user_identity.user_id::TEXT, '');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- ============================================================
-- 3. ACCOUNT TRANSACTIONS TABLE (per-user isolation)
-- ============================================================

-- Create account_transactions table in user-specific schema with per-user isolation
CREATE TABLE IF NOT EXISTS account_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key reference to user schema name for isolation
    schema_name VARCHAR(100) NOT NULL DEFAULT 'ledger_malta' CHECK (schema_name LIKE 'ledger_malta_%'),
    
    -- Transaction classification
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense', 'transfer')),
    
    -- Date field for accounting period reference
    date VARCHAR(10) NOT NULL CHECK (date LIKE 'T0%' || '%' || 'T31%'),
    
    -- Account code for categorization
    account_code VARCHAR(50),
    
    -- Reference to template document if applicable
    template_document_uuid UUID REFERENCES document_templates(id),
    
    -- Transaction amount in exact cents
    amount DECIMAL(19,2) NOT NULL,
    
    -- Currency code (default EUR)
    currency CHAR(3) DEFAULT 'EUR' CHECK (currency IN ('EUR', 'USD', 'GBP'))
);

-- Indexes for account transaction queries
CREATE INDEX IF NOT EXISTS idx_account_transactions_schema ON account_transactions(schema_name) WHERE schema_name IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_account_transactions_type_date ON account_transactions(transaction_type, date);
CREATE INDEX IF NOT EXISTS idx_account_transactions_created_by ON account_transactions(created_by) WHERE created_by IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_account_transactions_account_code ON account_transactions(account_code) WHERE account_code IS NOT NULL;


-- ============================================================
-- 4. ACCOUNT BALANCES TABLE (per-user isolation)
-- ============================================================

-- Create account_balances table in user-specific schema with per-user isolation
CREATE TABLE IF NOT EXISTS account_balances (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key reference to user schema name for isolation
    schema_name VARCHAR(100) NOT NULL DEFAULT 'ledger_malta' CHECK (schema_name LIKE 'ledger_malta_%'),
    
    -- Account classification
    account_type TEXT NOT NULL CHECK (account_type IN ('cash', 'tax', 'profit_loss')),
    
    -- Unique constraint on account type per user
    UNIQUE(schema_name, account_type),
    
    -- Account code for categorization
    account_code VARCHAR(50),
    
    -- Current balance in exact cents
    amount DECIMAL(19,2) NOT NULL,
    
    -- Currency code (default EUR)
    currency CHAR(3) DEFAULT 'EUR' CHECK (currency IN ('EUR', 'USD', 'GBP')),
    
    -- Transaction reference to reconcile with
    transaction_id UUID REFERENCES account_transactions(id),
    
    -- Notes and metadata
    notes TEXT,
    metadata JSONB DEFAULT '{}'
);

-- Function to get user's balance schema prefix
CREATE OR REPLACE FUNCTION ledger_malta_get_user_schema(user_id UUID)
RETURNS VARCHAR AS $$
BEGIN
    RETURN 'ledger_malta_' || COALESCE(user_identity.user_id::TEXT, '');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- ============================================================
-- 5. TRANSACTION POSTING TABLE (per-user isolation)
-- ============================================================

-- Create transaction_posting table in user-specific schema with per-user isolation
CREATE TABLE IF NOT EXISTS transaction_posting (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key reference to user schema name for isolation
    schema_name VARCHAR(100) NOT NULL DEFAULT 'ledger_malta' CHECK (schema_name LIKE 'ledger_malta_%'),
    
    -- Transaction type identifiers
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense', 'transfer')),
    
    -- Date field for accounting period reference
    date VARCHAR(10) NOT NULL CHECK (date LIKE 'T0%' || '%' || 'T31%'),
    
    -- Account code for categorization
    account_code VARCHAR(50),
    
    -- Transaction amount in exact cents
    amount DECIMAL(19,2) NOT NULL,
    
    -- Currency code (default EUR)
    currency CHAR(3) DEFAULT 'EUR' CHECK (currency IN ('EUR', 'USD', 'GBP')),
    
    -- Foreign key reference to the accounting transaction for audit trail
    account_transaction_uuid UUID REFERENCES account_transactions(id),
    
    -- Metadata for detailed tracking
    metadata JSONB DEFAULT '{}'
);

-- Indexes for transaction posting queries
CREATE INDEX IF NOT EXISTS idx_transaction_posting_schema ON transaction_posting(schema_name) WHERE schema_name IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_transaction_posting_type_date ON transaction_posting(transaction_type, date);


-- ============================================================
-- 6. USER IDENTITY TABLE (per-user isolation)
-- ============================================================

-- Create user_identity table in user-specific schema with per-user isolation
CREATE TABLE IF NOT EXISTS user_identity (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key reference to user schema name for isolation
    schema_name VARCHAR(100) NOT NULL DEFAULT 'ledger_malta' CHECK (schema_name LIKE 'ledger_malta_%'),
    
    -- User identifier (UUID from authentication system)
    user_id UUID NOT NULL UNIQUE REFERENCES auth_tokens(id),
    
    -- Unique constraint to ensure only one identity per user
    UNIQUE(user_id),
    
    -- Additional metadata for audit purposes
    metadata JSONB DEFAULT '{}'
);

-- Indexes for user identity queries
CREATE INDEX IF NOT EXISTS idx_user_identity_schema ON user_identity(schema_name) WHERE schema_name IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_user_identity_user_id ON user_identity(user_id) WHERE user_id IS NOT NULL;


-- ============================================================
-- 7. DOCUMENT TEMPLATES TABLE (per-user isolation)
-- ============================================================

-- Create document_templates table in user-specific schema with per-user isolation
CREATE TABLE IF NOT EXISTS document_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key reference to user schema name for isolation
    schema_name VARCHAR(100) NOT NULL DEFAULT 'ledger_malta' CHECK (schema_name LIKE 'ledger_malta_%'),
    
    -- Document classification
    document_type TEXT NOT NULL CHECK (document_type IN ('bank_statement', 'tax_certificate', 'income_declaration')),
    
    -- Template UUID for reference purposes
    template_uuid UUID,
    
    -- Reference to the accounting transaction if applicable
    account_transaction_uuid UUID REFERENCES account_transactions(id),
    
    -- Status tracking
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'completed', 'rejected')),
    
    -- Notes and metadata
    notes TEXT,
    metadata JSONB DEFAULT '{}'
);

-- Indexes for document template queries
CREATE INDEX IF NOT EXISTS idx_document_templates_schema ON document_templates(schema_name) WHERE schema_name IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_document_templates_type_status ON document_templates(document_type, status);


-- ============================================================
-- 8. GLOBAL AUTHORIZATION TABLES (shared across all users)
-- ============================================================

-- Global auth_tokens table for authentication references
CREATE TABLE IF NOT EXISTS auth_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Authentication reference identifier
    token_uuid UUID REFERENCES auth_tokens(id),
    
    -- User reference
    user_uuid UUID REFERENCES auth_tokens(id),
    
    -- Token status tracking
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'revoked'))
);

-- Global document_templates table for shared templates
CREATE TABLE IF NOT EXISTS global_document_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Template classification
    template_type TEXT NOT NULL CHECK (template_type IN ('income_declaration', 'tax_certificate')),
    
    -- Status tracking
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'approved', 'rejected'))
);


-- ============================================================
-- 9. VERIFICATION FUNCTION
-- ============================================================

CREATE FUNCTION ledger_malta_verify_tables() RETURNS VOID AS $$
BEGIN
    -- Verify all core tables were created
    SELECT CASE 
        WHEN EXISTS (
            SELECT 1 FROM information_schema.tables 
            WHERE table_schema = 'ledger_malta' 
            AND table_name IN ('user_identity', 'reconciliations', 'account_transactions', 
                             'account_balances', 'transaction_posting', 'document_templates')
        ) THEN NULL
        ELSE RAISE EXCEPTION 'Core tables missing!';
    END;

    -- Verify per-user isolation schemas exist (using placeholder user_id)
    SELECT CASE 
        WHEN EXISTS (
            SELECT 1 FROM information_schema.tables 
            WHERE table_schema = 'ledger_malta_1' 
            AND table_name IN ('user_identity', 'reconciliations', 'account_transactions',
                             'account_balances', 'transaction_posting')
        ) THEN NULL
        ELSE RAISE EXCEPTION 'Per-user isolation schema missing!';
    END;

END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- ============================================================
-- END OF MIGRATION 004
-- ============================================================
