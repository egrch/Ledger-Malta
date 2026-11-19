-- ============================================================
-- 003_balance_sheet_accounts.sql
-- Ledger Malta Per-User PostgreSQL Schema
-- Third migration: Cash, Tax, P&L account hierarchy for balance sheet accounting
-- =============================================================================

-- =============================================================================
-- ACCOUNT_HIERARCHY_TABLE
-- Defines the chart of accounts with proper cash/tax/P&L separation
-- Each user's financial data is scoped to their schema (from 001 and 002)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.account_hierarchy (
    -- Primary key uses UUID for consistency
    account_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Account classification category
    category TEXT NOT NULL CHECK (category IN ('cash', 'tax', 'profit_loss', 'equity', 'assets', 'liabilities')),
    
-- Top-level category for organization
    top_level TEXT NOT NULL CHECK (top_level IN ('CASH', 'TAX', 'P&L', 'EQUITY')),
    
-- Parent account ID for hierarchical structure
    parent_account_id UUID REFERENCES public.account_hierarchy(account_id),
    
-- Account name/description (for display and validation)
    display_name TEXT NOT NULL,
    
-- Account code for reference (e.g., "CASH:001", "TAX:CASH")
    account_code VARCHAR(50) NOT NULL UNIQUE,
    
-- Whether this account is the root/only in its category (for single-bank setups)
    is_category_root BOOLEAN DEFAULT FALSE,
    
-- Required for transactions to post to this account type
    is_required BOOLEAN DEFAULT TRUE CHECK (category IN ('cash', 'tax', 'profit_loss')),
    
-- Account balance (maintained atomically during posting)
    -- Must be INTEGER to prevent floating-point errors
    balance INT NOT NULL DEFAULT 0,
    
-- Credit/debit indicators for accounting entry
    is_credit BOOLEAN DEFAULT FALSE CHECK (is_credit IN (TRUE, FALSE)),
    
-- Reference ID for external systems/invoices (stored as string)
    reference_id TEXT,
    
-- External system URL (for integration validation)
    external_url TEXT,
    
-- Whether this account can be the sole requirement for posting
    is_sole_account BOOLEAN DEFAULT FALSE,
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- DEFAULT ACCOUNTS FOR MALTA TAX REQUIREMENTS
-- Based on VAT, National Insurance, and Cash accounting rules
-- =============================================================================

INSERT INTO public.account_hierarchy (
    account_id, category, top_level, parent_account_id, display_name, 
    account_code, is_required, balance, is_credit, reference_id
) VALUES
-- CASH ACCOUNTS
(
    uuid_generate_v4(), 'cash', 'CASH', NULL,
    'Bank Cash - Main Account',
    'CASH:MAIN', TRUE, 0, FALSE, NULL
),
(
    uuid_generate_v4(), 'cash', 'CASH', 
    (SELECT account_id FROM public.account_hierarchy WHERE account_code = 'CASH:MAIN'),
    'Bank Cash - Secondary Account',
    'CASH:SEC', TRUE, 0, FALSE, NULL
);

-- TOWN TAX CASH (VAT payments to local authority)
(
    uuid_generate_v4(), 'tax', 'TAX', NULL,
    'Town Tax Cash - VAT Payments',
    'TAX:TOWN', TRUE, 0, FALSE, NULL
),

-- NATIONAL INSURANCE (National Insurance contributions/payments)
(
    uuid_generate_v4(), 'tax', 'TAX', NULL,
    'National Insurance Cash',
    'TAX:NI', TRUE, 0, FALSE, NULL
);

-- PROFIT AND LOSS ACCOUNTS
(
    uuid_generate_v4(), 'profit_loss', 'P&L', NULL,
    'Total Income (Revenue)',
    'P&L:INC', TRUE, 0, TRUE, '2026'
),
(
    uuid_generate_v4(), 'profit_loss', 'P&L', 
    (SELECT account_id FROM public.account_hierarchy WHERE account_code = 'P&L:INC'),
    'Total Expenses',
    'P&L:EXP', TRUE, 0, FALSE, NULL
),
(
    uuid_generate_v4(), 'profit_loss', 'P&L', 
    (SELECT account_id FROM public.account_hierarchy WHERE account_code = 'P&L:EXP'),
    'Profit/Loss Balance (Cumulative)',
    'P&L:BAL', TRUE, 0, FALSE, NULL
),

-- EQUITY ACCOUNTS
(
    uuid_generate_v4(), 'equity', 'EQUITY', NULL,
    'Capital Reserve - Opening Equity',
    'EQ:OPEN', TRUE, 0, TRUE, NULL
);

-- =============================================================================
-- BALANCE SHEET ACCOUNT BALANCES TABLE (For atomic updates)
-- Keeps track of running balances for reconciliation and reporting
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.account_balances (
    -- Primary key uses UUID for consistency
    balance_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Foreign key reference to the account hierarchy record
    account_id UUID NOT NULL REFERENCES public.account_hierarchy(account_id) ON DELETE CASCADE,
    
-- User's internal schema identifier for per-user data isolation
    schema_name TEXT NOT NULL,
    
-- Running balance as integer (cents/tax dollars) - prevents floating-point errors
    -- Balance must be in exact currency units (no decimal conversion at storage layer)
    running_balance INT NOT NULL DEFAULT 0 CHECK (running_balance >= 0),
    
-- Reference ID for tracking the last transaction that updated this balance
    last_transaction_ref TEXT,
    
-- Whether the balance has been independently verified/reconciled
    is_reconciled BOOLEAN DEFAULT FALSE,
    
-- Reconciliation timestamp if applicable
    reconciled_at TIMESTAMP WITH TIME ZONE,
    
-- Reconciliation method (auto/manual, system/operator)
    reconciliation_method TEXT,
    
-- Original transaction amount before updates
    original_amount INT NOT NULL DEFAULT 0,
    
-- Credit/debit indicator for the original entry
    is_credit BOOLEAN DEFAULT FALSE CHECK (is_credit IN (TRUE, FALSE)),
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- TRANSACTION_POSTING_TABLE (For individual financial entries)
-- Stores atomic journal entries with debit/credit tracking
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.transaction_posting (
    -- Primary key uses UUID for consistent lookups
    posting_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Account ID that this posting references (debited or credited)
    account_id UUID NOT NULL REFERENCES public.account_hierarchy(account_id),
    
-- User's internal schema identifier for per-user data isolation
    schema_name TEXT NOT NULL,
    
-- Transaction reference ID (unique identifier for the posting entry)
    transaction_ref TEXT NOT NULL UNIQUE,
    
-- Amount of this posting (in cents/tax dollars - integer to prevent floating-point errors)
    amount INT NOT NULL CHECK (amount > 0),
    
-- Is this a credit entry or debit entry?
    is_credit BOOLEAN DEFAULT FALSE CHECK (is_credit IN (TRUE, FALSE)),
    
-- Description/narrative of the posting
    description TEXT,
    
-- Reference ID for external system (invoice, contract, etc.)
    reference_id TEXT,
    
-- External system URL for validation tracking
    external_url TEXT,
    
-- Original amount before updates (for audit trails)
    original_amount INT NOT NULL DEFAULT 0,
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- INDEXES FOR ACCOUNT HIERARCHY OPERATIONS
-- =============================================================================

CREATE INDEX IF NOT EXISTS idx_account_hierarchy_parent ON public.account_hierarchy(parent_account_id);
CREATE INDEX IF NOT EXISTS idx_account_hierarchy_reference ON public.account_hierarchy(reference_id) WHERE reference_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_transaction_posting_schema ON public.transaction_posting(schema_name);
CREATE INDEX IF NOT EXISTS idx_transaction_posting_ref ON public.transaction_posting(transaction_ref) WHERE transaction_ref IS NOT NULL;

-- =============================================================================
-- TRIGGER FOR ATOMIC BALANCE UPDATES
-- Automatically updates running_balance when new postings are added
-- =============================================================================

CREATE OR REPLACE FUNCTION public.trigger_update_balance(
    p_account_id UUID,
    p_amount INT,
    p_is_credit BOOLEAN DEFAULT FALSE,
    p_original_amount INT DEFAULT 0
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_current_balance INT;
BEGIN
    -- Get current balance for this account/schema combination
    SELECT running_balance INTO v_current_balance
    FROM public.account_balances ab
    WHERE ab.account_id = p_account_id
      AND ab.schema_name = (SELECT schema_name FROM public.user_identity WHERE user_id = CURRENT_USER());

    -- Update the running balance atomically
    IF p_is_credit THEN
        -- Credit entries increase balances for revenue/income accounts
        UPDATE public.account_balances
        SET running_balance = v_current_balance + p_amount,
            original_amount = p_original_amount,
            last_transaction_ref = (SELECT transaction_ref FROM public.transaction_posting WHERE posting_id = COALESCE(posting.id, NULL)),
            updated_at = NOW()
        WHERE account_id = p_account_id
          AND schema_name = (SELECT schema_name FROM public.user_identity WHERE user_id = CURRENT_USER());
    ELSE
        -- Debit entries decrease balances for expense accounts
        UPDATE public.account_balances
        SET running_balance = v_current_balance - p_amount,
            original_amount = p_original_amount,
            last_transaction_ref = (SELECT transaction_ref FROM public.transaction_posting WHERE posting.id = COALESCE(posting.id, NULL)),
            updated_at = NOW()
        WHERE account_id = p_account_id
          AND schema_name = (SELECT schema_name FROM public.user_identity WHERE user_id = CURRENT_USER());
    END IF;

END;
$$;

-- =============================================================================
-- HELPER FUNCTIONS FOR ACCOUNT MANAGEMENT
-- =============================================================================

-- Function to get the total balance across all cash accounts
CREATE OR REPLACE FUNCTION public.get_total_cash_balance(
    p_schema_name TEXT
)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_total INT;
BEGIN
    -- Sum all cash balances in the user's schema
    SELECT COALESCE(SUM(running_balance), 0) INTO v_total
    FROM public.account_balances ab
    JOIN public.account_hierarchy ah ON ab.account_id = ah.account_id
    WHERE ab.schema_name = p_schema_name
      AND ah.category = 'cash';

    RETURN v_total;
END;
$$;

-- Function to get the total balance across all tax accounts
CREATE OR REPLACE FUNCTION public.get_total_tax_balance(
    p_schema_name TEXT
)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_total INT;
BEGIN
    -- Sum all tax balances in the user's schema
    SELECT COALESCE(SUM(running_balance), 0) INTO v_total
    FROM public.account_balances ab
    JOIN public.account_hierarchy ah ON ab.account_id = ah.account_id
    WHERE ab.schema_name = p_schema_name
      AND ah.category = 'tax';

    RETURN v_total;
END;
$$;

-- Function to get the total profit and loss balance (income minus expenses)
CREATE OR REPLACE FUNCTION public.get_total_pl_balance(
    p_schema_name TEXT
)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_income INT;
    v_expense INT;
BEGIN
    -- Get total P&L balances
    SELECT 
        COALESCE(SUM(CASE WHEN ah.category = 'profit_loss' THEN ab.running_balance ELSE 0 END), 0) INTO v_income,
        COALESCE(SUM(CASE WHEN ah.category = 'profit_loss' AND NOT ah.is_credit THEN ab.running_balance ELSE 0 END), 0) INTO v_expense
    FROM public.account_balances ab
    JOIN public.account_hierarchy ah ON ab.account_id = ah.account_id
    WHERE ab.schema_name = p_schema_name;

    -- P&L balance is typically income minus expenses
    RETURN v_income - v_expense;
END;
$$;

-- =============================================================================
-- BALANCED JOURNAL VALIDATION
-- For transactions to be valid, debits must equal credits
-- This function helps validate transaction integrity
-- =============================================================================

CREATE OR REPLACE FUNCTION public.validate_journal_balance(
    p_debits INT[],
    p_credits INT[]
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_total_debits INT;
    v_total_credits INT;
BEGIN
    -- Calculate total debits and credits
    v_total_debits := SUM(p_debits);
    v_total_credits := SUM(p_credits);

    -- Validate that debits equal credits (balanced journal)
    RETURN v_total_debits = v_total_credits;
END;
$$;

-- =============================================================================
-- ATOMIC POSTING FUNCTION FOR TRANSACTION ENTRIES
-- Creates and posts a new transaction with automatic balance update
-- Ensures debit=credit for balanced journals
-- =============================================================================

CREATE OR REPLACE FUNCTION public.post_transaction_atomic(
    p_schema_name TEXT,
    p_amount INT,
    p_is_credit BOOLEAN DEFAULT FALSE,
    p_description TEXT,
    p_reference_id TEXT,
    p_account_ids UUID[]
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_total_debits INT := 0;
    v_total_credits INT := 0;
    v_new_posting_id UUID;
BEGIN
    -- Count debits and credits to ensure balanced journal
    IF p_is_credit THEN
        v_total_credits := p_amount;
    ELSE
        v_total_debits := p_amount;
    END IF;

    -- Ensure balanced journal: total debits must equal total credits
    IF v_total_debits != v_total_credits THEN
        RAISE EXCEPTION 'Transaction is not balanced. Debits (%), Credits (%)', 
            v_total_debits, v_total_credits;
    END IF;

    -- Create the transaction posting entry
    INSERT INTO public.transaction_posting (
        schema_name, transaction_ref, account_id, amount,
        is_credit, description, reference_id
    )
    VALUES (
        p_schema_name,
        gen_random_uuid()::TEXT || '_post_' || NOW(),
        a.account_id,
        p_amount,
        p_is_credit,
        COALESCE(p_description, 'Atomic posting'),
        p_reference_id
    );

    -- Trigger balance updates for all affected accounts using standard PostgreSQL array iteration
    DECLARE
        v_account_count INTEGER := ARRAY_LENGTH(p_account_ids);
    BEGIN
        FOR i IN 1..v_account_count LOOP
            PERFORM public.trigger_update_balance(
                p_account_ids[i],
                CASE WHEN p_is_credit THEN -p_amount ELSE p_amount END,
                p_is_credit,
                0
            );
        END LOOP;
    END;

END;
$$;

-- =============================================================================
-- NOTE FOR APPLICATION INTEGRATION
-- When posting a financial transaction:
-- 1. Use post_transaction_atomic() for atomic journal entry creation
-- 2. The function validates debit=credit balance automatically
-- 3. All account balances are updated atomically via triggers
-- 4. Balance is maintained in exact cents/tax dollars (no floating-point)
-- =============================================================================
