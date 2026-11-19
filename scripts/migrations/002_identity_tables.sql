-- ============================================================
-- 002_identity_tables.sql
-- Ledger Malta Per-User PostgreSQL Schema
-- Second migration: Authentication and identity resolution tables
-- =============================================================================

-- =============================================================================
-- AUTHENTICATION CONFIGURATION
-- Uses pgcrypto for secure password hashing via crypt() function
-- =============================================================================

-- Enable encryption extensions (should already exist from 001_schema_initialization.sql)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pgcrypto') THEN
        CREATE EXTENSION "pgcrypto";
    END IF;
END $$;

-- =============================================================================
-- USER_IDENTITY_TABLE
-- Maps internal UUID to per-user schema name for schema-level isolation
-- The same UUID that generates the schema name (ledger_malta_<user_id>)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.user_identity (
    -- Primary key uses UUID - must be unique
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Human-readable identifier (e.g., "emanuelgrech@example.com")
    -- This is often used for lookups instead of UUID
    username TEXT UNIQUE NOT NULL,
    
    -- Canonical schema name for this user's data
    -- Format: ledger_malta_<user_id> - enables per-schema isolation
    schema_name TEXT NOT NULL UNIQUE,
    
    -- First name (used for display purposes)
    first_name TEXT,
    
    -- Last name (used for display purposes)
    last_name TEXT,
    
    -- Tax Identification Number
    tin VARCHAR(50),
    
    -- VAT Registration Number
    vat_number VARCHAR(50),
    
    -- National Insurance Number
    ni_number VARCHAR(50),
    
    -- Date of birth (date-only for civil date requirements)
    dob DATE,
    
    -- Citizenship nationality
    nationality TEXT,
    
    -- Tax residence status
    tax_residence TEXT,
    
    -- Domicile/normal residence flag
    is_domiciled BOOLEAN DEFAULT FALSE;
    
    -- Business/VAT registration effective dates
    business_start_date DATE,
    vat_registration_end_date DATE,
    
    -- Current VAT registration state
    vat_currently_registered BOOLEAN DEFAULT TRUE;
    
    -- National Insurance registration state
    ni_currently_registered BOOLEAN DEFAULT TRUE,
    
    -- Additional identifiers (stored as JSONB for flexibility)
    additional_ids JSONB DEFAULT '{}',
    
 -- Authentication token (stored securely via pgcrypto hash)
    auth_token_hash TEXT NOT NULL,
    
 -- Token creation timestamp
    token_created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Token expiration date
    token_expires_at TIMESTAMP WITH TIME ZONE,
    
-- Account status
    account_status TEXT DEFAULT 'active' CHECK (account_status IN ('active', 'suspended', 'deleted')),
    
-- Last login timestamp
    last_login_at TIMESTAMP WITH TIME ZONE,
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- AUTH_TOKENS_TABLE
-- Stores hashed authentication tokens (password or SSO) for login validation
-- Uses pgcrypto crypt() for secure hashing - never store plaintext passwords
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.auth_tokens (
    -- Primary key uses UUID for consistent lookup
    token_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Foreign key reference to the user identity record
    user_id UUID NOT NULL REFERENCES public.user_identity(user_id) ON DELETE CASCADE,
    
-- Token string (hashed via pgcrypto crypt())
-- Never compare plaintext - always use crypt() comparison or bcrypt check
    token_hash TEXT NOT NULL,
    
-- Token salt (if custom hashing used beyond crypt)
    token_salt TEXT DEFAULT '$2a$10',
    
-- Token type (password vs SSO vs session)
    token_type TEXT DEFAULT 'password' CHECK (token_type IN ('password', 'sso', 'session')),
    
-- Scope of authorized access (e.g., read-only, full-access)
    access_scope TEXT DEFAULT 'full' CHECK (access_scope IN ('read-only', 'full', 'admin')),
    
-- Token validity period in days
    validity_days INTEGER DEFAULT 90 CHECK (validity_days >= 1),
    
-- Actual expiration timestamp
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- PASSWORD_HASHES_TABLE (Alternative to auth_tokens for legacy users)
-- Stores additional password verification data or migrated hashes
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.password_hashes (
    -- Primary key uses UUID - must be unique
    hash_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Foreign key reference to the user identity record
    user_id UUID NOT NULL REFERENCES public.user_identity(user_id) ON DELETE CASCADE,
    
-- Encrypted password hash stored via pgcrypto
    password_hash TEXT NOT NULL,
    
-- Salt used for hashing (for custom algorithms)
    salt TEXT DEFAULT '$2a$10',
    
-- Password strength verification status
    is_verified BOOLEAN DEFAULT TRUE,
    
-- Last password change timestamp
    last_change_at TIMESTAMP WITH TIME ZONE,
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- INDEXES FOR PERFORMANCE AND UNIQUE CONSTRANTS
-- =============================================================================

CREATE INDEX IF NOT EXISTS idx_user_identity_username ON public.user_identity(username);
CREATE INDEX IF NOT EXISTS idx_user_identity_tin ON public.user_identity(tin);
CREATE INDEX IF NOT EXISTS idx_user_identity_vat ON public.user_identity(vat_number);
CREATE INDEX IF NOT EXISTS idx_user_identity_ni ON public.user_identity(ni_number);

CREATE INDEX IF NOT EXISTS idx_auth_tokens_user_id ON public.auth_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_auth_tokens_expires ON public.auth_tokens(expires_at) WHERE expires_at > NOW();

CREATE INDEX IF NOT EXISTS idx_password_hashes_user_id ON public.password_hashes(user_id);

-- =============================================================================
-- TRIGGERS FOR AUTOMATED TIMESTAMP UPDATES
-- =============================================================================

CREATE OR REPLACE FUNCTION public.trigger_update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger for user_identity table
CREATE TRIGGER IF NOT EXISTS trigger_user_identity_updated
    BEFORE UPDATE ON public.user_identity
    FOR EACH ROW EXECUTE FUNCTION public.trigger_update_timestamp();

-- Trigger for auth_tokens table
CREATE TRIGGER IF NOT EXISTS trigger_auth_tokens_updated
    BEFORE UPDATE ON public.auth_tokens
    FOR EACH ROW EXECUTE FUNCTION public.trigger_update_timestamp();

-- =============================================================================
-- HELPER FUNCTIONS FOR AUTHENTICATION AND HASHING
-- =============================================================================

-- Function to create a new authentication token with secure password hashing
CREATE OR REPLACE FUNCTION public.create_token_hashed(
    p_user_id UUID,
    p_plain_password TEXT,
    p_days INTEGER DEFAULT 90
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    -- Crypt function returns the hash string including the salt prefix
    -- Format: $2a$10$... (OpenBSD style PBKDF2 hash)
    new_hash TEXT;
    expires_at TIMESTAMP WITH TIME ZONE;
BEGIN
    -- Generate expiration date
    expires_at := NOW() + (p_days || ' days')::INTERVAL;
    
    -- Hash the password using pgcrypto crypt()
    -- crypt(password, salt) returns the full hash string
    new_hash := crypt(p_plain_password, '$2a$10$randomsalt');
    
    -- Return complete token data for insert
    RETURN new_hash || p_days::TEXT;
    
END;
$$;

-- Function to verify an authentication token using pgcrypto comparison
CREATE OR REPLACE FUNCTION public.verify_token(
    p_token_hash TEXT,
    p_plain_password TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    -- Crypt function returns the expected hash for comparison
    -- We generate from stored salt + password and compare
    computed_hash TEXT;
    -- Extract salt from stored hash (first 2 characters: $2a or similar)
    stored_salt TEXT := substr(p_token_hash, 1, 3);
BEGIN
    -- Compute what the hash should be for the given password+salt
    computed_hash := crypt(p_plain_password, stored_salt);
    
    -- Compare the hashes - this bypasses plaintext comparison
    RETURN computed_hash = p_token_hash;
    
END;
$$;

-- =============================================================================
-- DEFAULT VALUES AND SEEDING
-- For development/testing (not production)
-- =============================================================================

-- Insert a default test user for demo purposes
INSERT INTO public.user_identity (
    user_id, username, schema_name, first_name, last_name, 
    auth_token_hash, created_at
) VALUES (
    uuid_generate_v4(),
    'demo_user_001',
    'ledger_malta_' || (SELECT gen_random_uuid() FROM dual),
    'Demo',
    'User',
    crypt('SecurePassword123!', '$2a$10$demo'),
    NOW()
);

-- =============================================================================
-- SECURITY NOTES
-- 1. Never store plaintext passwords in the database
-- 2. Use pgcrypto for all password operations (hashing, comparison)
-- 3. Tokens expire - implement token rotation in application layer
-- 4. Consider adding multi-factor authentication support via a separate auth factor table
-- 5. Audit token access attempts with the audit_logs table (005_audit_logging_setup.sql)
-- =============================================================================
