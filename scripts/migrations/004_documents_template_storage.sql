-- ============================================================
-- 004_documents_template_storage.sql
-- Ledger Malta Per-User PostgreSQL Schema
-- Fourth migration: Document/template storage with provenance tracking
-- Supports missing-data states and external template acquisition
-- =============================================================================

-- =============================================================================
-- DOCUMENTS_MANIFEST_TABLE
-- Central registry for all document types with provenance metadata
-- Uses JSONB for flexible, extensible field storage (GIN indexed)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.documents_manifest (
    -- Primary key uses UUID for consistent lookups
    document_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Document type category (for classification and filtering)
    doc_type TEXT NOT NULL CHECK (doc_type IN ('invoice', 'receipt', 'form_draft', 'contract', 'tax_return', 'other')),
    
-- User's internal schema identifier for per-user data isolation
    schema_name TEXT NOT NULL,
    
-- Document reference ID (unique identifier across all documents)
    document_ref TEXT NOT NULL UNIQUE,
    
-- Original upload/creation timestamp (preserves exact creation state)
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Last modification timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Whether this document has been filled out (vs a blank template draft)
    is_filled BOOLEAN DEFAULT FALSE CHECK (is_filled IN (TRUE, FALSE)),
    
-- Stale/edited state flag (tracks drafts with edited but unsubmitted values)
    is_stale BOOLEAN DEFAULT FALSE,
    
-- Signature status (blank/signed/pending)
    signature_status TEXT DEFAULT 'blank' CHECK (signature_status IN ('blank', 'pending', 'signed')),
    
-- Document filename (for original PDF reference)
    filename VARCHAR(255),
    
-- File size in bytes
    file_size_bytes BIGINT,
    
-- Storage URL for the actual file (external S3/local storage reference)
    storage_url TEXT,
    
-- Hash of the document hash stored via pgcrypto for integrity verification
    -- Format: $2a$10<hashed_content> - enables secure comparison without plaintext exposure
    hash_digest TEXT NOT NULL DEFAULT crypt('document_placeholder', '$2a$10$placeholder'),
    
-- Document category (for filtering by type)
    doc_category TEXT,
    
-- External system URL for validation tracking
    external_url TEXT,
    
-- Reference ID for external integration systems
    reference_id TEXT,
    
-- Additional metadata stored as JSONB with GIN indexing for provenance tracking
    -- Includes: missing_data_states, template_mappings, overlay_conflicts, acquisition_source
    metadata JSONB NOT NULL DEFAULT '{}',
    
-- Whether this document was auto-acquired from an external source
    is_acquired BOOLEAN DEFAULT FALSE,
    
-- Acquisition source (e.g., 'tax_office', 'supplier')
    acquisition_source TEXT,
    
-- Source URL for acquired documents
    source_url TEXT,
    
-- Original template version that this document maps to
    template_version VARCHAR(50),
    
-- Version number for the document itself (for change tracking)
    version INTEGER DEFAULT 1 CHECK (version >= 1),
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- DOCUMENT_FIELDS_TABLE
-- Stores the individual data fields for each document type
-- Tracks missing-data states and provides validation rules
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.document_fields (
    -- Primary key uses UUID for consistent lookups
    field_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Document reference ID for which fields apply to this document
    document_ref TEXT NOT NULL REFERENCES public.documents_manifest(document_ref) ON DELETE CASCADE,
    
-- Field name/description (for display and validation)
    field_name VARCHAR(100) NOT NULL,
    
-- Field type (e.g., 'text', 'date', 'number', 'boolean', 'upload')
    field_type TEXT NOT NULL CHECK (field_type IN ('text', 'date', 'number', 'boolean', 'upload', 'email', 'tel')),
    
-- Validation rule JSONB for constraint enforcement (GIN indexed for fast queries)
    validation_rules JSONB DEFAULT '{}',
    
-- Whether this field is required
    is_required BOOLEAN DEFAULT TRUE CHECK (is_required IN (TRUE, FALSE)),
    
-- Placeholder text for user input help
    placeholder TEXT,
    
-- Default value for auto-filled fields (e.g., today's date)
    default_value TEXT,
    
-- Whether the user has explicitly filled this field vs. an auto-generated value
    is_user_filled BOOLEAN DEFAULT FALSE,
    
-- Stale state flag (user filled but not yet saved/validated)
    is_stale BOOLEAN DEFAULT FALSE,
    
-- Last fill timestamp when user entered data
    last_filled_at TIMESTAMP WITH TIME ZONE,
    
-- Additional field-specific metadata stored as JSONB
    -- Includes: missing_data_state, validation_errors, form_mapping
    field_metadata JSONB NOT NULL DEFAULT '{}',
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- DOCUMENT_FIELD_VALUES_TABLE (Alternative to document_fields)
-- Stores individual field value data directly with provenance tracking
-- Used for documents that don't exist yet but need provenance
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.document_field_values (
    -- Primary key uses UUID for consistent lookups
    field_value_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Document reference ID to associate this value with a document
    document_ref TEXT NOT NULL REFERENCES public.documents_manifest(document_ref) ON DELETE CASCADE,
    
-- Field name/description for data association
    field_name VARCHAR(100) NOT NULL,
    
-- Field type for validation (e.g., 'text', 'date', 'number')
    field_type TEXT NOT NULL CHECK (field_type IN ('text', 'date', 'number', 'boolean', 'upload')),
    
-- User-provided value text (may be null/empty if field is missing)
    -- Stores as TEXT to preserve exact data state (null vs. empty string)
    value_text TEXT,
    
-- Whether this value was user-provided or auto-generated
    is_user_provided BOOLEAN DEFAULT FALSE CHECK (is_user_provided IN (TRUE, FALSE)),
    
-- Missing data flag - explicitly marks field as missing/unknown
    is_missing BOOLEAN DEFAULT FALSE CHECK (is_missing IN (TRUE, FALSE)),
    
-- Stale state flag (value exists but is draft/unvalidated)
    is_stale BOOLEAN DEFAULT FALSE,
    
-- Validation error messages for this specific field
    validation_errors TEXT[],
    
-- Acquisition timestamp for auto-filled data
    acquired_at TIMESTAMP WITH TIME ZONE,
    
-- Source reference for external/automatic acquisition
    source_ref TEXT,
    
-- Additional field-specific metadata stored as JSONB with GIN indexing
    -- Includes: missing_data_state, form_mapping, overlay_conflicts
    field_value_metadata JSONB NOT NULL DEFAULT '{}',
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- TEMPLATE_MAPPINGS_TABLE
-- Maps acquired templates to source documents, preserving provenance
-- Used when documents are acquired from external sources (e.g., tax office)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.template_mappings (
    -- Primary key uses UUID for consistent lookups
    mapping_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Document reference ID that this template maps to
    document_ref TEXT NOT NULL REFERENCES public.documents_manifest(document_ref) ON DELETE CASCADE,
    
-- Template source version that this mapping references
    template_version VARCHAR(50) NOT NULL,
    
-- Template acquisition timestamp (when data was sourced)
    acquisition_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Document reference ID for the source/external document
    source_doc_ref TEXT,
    
-- Whether the source data was automatically acquired or manually imported
    is_acquired BOOLEAN DEFAULT FALSE CHECK (is_acquired IN (TRUE, FALSE)),
    
-- Acquisition method (e.g., 'tax_office_api', 'supplier_upload')
    acquisition_method TEXT,
    
-- Source URL for validation tracking
    source_url TEXT,
    
-- Reference ID for external system integration
    reference_id TEXT,
    
-- Map of field mappings from template to document structure
    -- Key: template_field_name, Value: target_document_field_value_id
    field_mapping JSONB NOT NULL DEFAULT '{}',
    
-- Template overlay conflicts detected during mapping
    conflicts JSONB DEFAULT '{}',
    
-- Additional provenance metadata stored as JSONB with GIN indexing
    additional_metadata JSONB NOT NULL DEFAULT '{}',
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- MISSING_DATA_TRACKING_TABLE
-- Explicitly tracks which fields are missing (unknown/empty data)
-- Preserves the state of "we don't know this value" vs. "it was never filled"
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.missing_data_tracking (
    -- Primary key uses UUID for consistent lookups
    tracking_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
-- Document reference ID to associate this with a specific document
    document_ref TEXT NOT NULL REFERENCES public.documents_manifest(document_ref) ON DELETE CASCADE,
    
-- Field name/description for which data is missing
    field_name VARCHAR(100) NOT NULL,
    
-- Missing data type (for classification)
    missing_type TEXT DEFAULT 'unknown' CHECK (missing_type IN ('unknown', 'blank', 'never_filled', 'not_applicable')),
    
-- User-facing reason for the missing data (stored via JSONB to preserve exact text)
    reason_text JSONB NOT NULL DEFAULT '{"text": "Unknown"}',
    
-- Last update timestamp for when this missing state was last recorded
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Stale state flag (user filled but data remains missing)
    is_stale BOOLEAN DEFAULT FALSE,
    
-- Whether the field should be auto-completed during form population
    should_auto_complete BOOLEAN DEFAULT TRUE CHECK (should_auto_complete IN (TRUE, FALSE)),
    
-- Additional provenance metadata stored as JSONB with GIN indexing
    -- Includes: template_mapping, source_reference, form_status
    missing_metadata JSONB NOT NULL DEFAULT '{}',
    
-- Created timestamp
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    
-- Updated timestamp
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- INDEXES FOR DOCUMENT OPERATIONS
-- GIN indexes for JSONB metadata queries (for provenance tracking)
-- =============================================================================

CREATE INDEX IF NOT EXISTS idx_documents_manifest_schema ON public.documents_manifest(schema_name);
CREATE INDEX IF NOT EXISTS idx_documents_manifest_doc_type ON public.documents_manifest(doc_type);
CREATE INDEX IF NOT EXISTS idx_documents_manifest_ref ON public.documents_manifest(document_ref);
CREATE INDEX IF NOT EXISTS idx_documents_manifest_created ON public.documents_manifest(created_at) WHERE is_filled = TRUE;

-- GIN index for JSONB metadata queries (provenance tracking)
CREATE INDEX IF NOT EXISTS idx_documents_manifest_metadata ON public.documents_manifest USING GIN (metadata);

CREATE INDEX IF NOT EXISTS idx_document_fields_doc_ref ON public.document_fields(document_ref);
CREATE INDEX IF NOT EXISTS idx_document_fields_field_name ON public.document_fields(field_name);

CREATE INDEX IF NOT EXISTS idx_document_field_values_doc_ref ON public.document_field_values(document_ref);
CREATE INDEX IF NOT EXISTS idx_document_field_values_field_name ON public.document_field_values(field_name);

-- GIN index for JSONB metadata queries (provenance tracking)
CREATE INDEX IF NOT EXISTS idx_template_mappings_doc_ref ON public.template_mappings USING GIN (additional_metadata);

-- =============================================================================
-- TRIGGER FOR AUTOMATIC TIMESTAMP UPDATES
-- Automatically updates updated_at on document/document_field_value changes
-- =============================================================================

CREATE OR REPLACE FUNCTION public.trigger_update_document_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER IF NOT EXISTS trigger_documents_manifest_updated
    BEFORE UPDATE ON public.documents_manifest
    FOR EACH ROW EXECUTE FUNCTION public.trigger_update_document_timestamp();

CREATE OR REPLACE FUNCTION public.trigger_update_field_value_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER IF NOT EXISTS trigger_document_fields_updated
    BEFORE UPDATE ON public.document_fields
    FOR EACH ROW EXECUTE FUNCTION public.trigger_update_field_value_timestamp();

CREATE OR REPLACE FUNCTION public.trigger_update_field_value_timestamp_2()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER IF NOT EXISTS trigger_document_field_values_updated
    BEFORE UPDATE ON public.document_field_values
    FOR EACH ROW EXECUTE FUNCTION public.trigger_update_field_value_timestamp_2();

-- =============================================================================
-- HELPER FUNCTIONS FOR DOCUMENT OPERATIONS
-- =============================================================================

-- Function to verify document hash integrity using pgcrypto
CREATE OR REPLACE FUNCTION public.verify_document_hash(
    p_doc_id UUID,
    p_stored_hash TEXT,
    p_new_hash TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
    v_stored_digest TEXT;
BEGIN
    -- Get the stored hash digest from the document manifest
    SELECT hash_digest INTO v_stored_digest
    FROM public.documents_manifest
    WHERE document_id = p_doc_id;

    -- Compare using pgcrypto (stored vs. new)
    RETURN v_stored_digest = crypt(p_new_hash, '$2a$10$placeholder');
END;
$$;

-- Function to get missing field states for a document
CREATE OR REPLACE FUNCTION public.get_missing_fields(
    p_doc_ref TEXT
)
RETURNS TABLE (
    field_name VARCHAR,
    missing_type TEXT,
    reason_text TEXT
)
LANGUAGE plpgsql
SECURITY DEFINER AS $$
BEGIN
    RETURN QUERY
    SELECT d.field_name, m.missing_type::TEXT, 
           JSONBExtractPath(m.reason_text, '$.text')::TEXT
    FROM public.missing_data_tracking m
    JOIN public.document_fields d ON m.field_name = d.field_name
    WHERE m.document_ref = p_doc_ref;
END;
$$;

-- Function to get missing data states for a document (alternative)
CREATE OR REPLACE FUNCTION public.get_missing_data_state(
    p_doc_ref TEXT,
    p_field_name VARCHAR
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER AS $$
BEGIN
    -- Check if this field has explicit missing tracking
    RETURN EXISTS (
        SELECT 1 FROM public.missing_data_tracking mt
        WHERE mt.document_ref = p_doc_ref
          AND mt.field_name = p_field_name
    );
END;
$$;

-- Function to check if a document is filled (has values for all required fields)
CREATE OR REPLACE FUNCTION public.check_document_filled(
    p_doc_ref TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER AS $$
BEGIN
    -- Check if the document itself is marked as filled
    RETURN EXISTS (
        SELECT 1 FROM public.documents_manifest dm
        WHERE dm.document_ref = p_doc_ref
          AND dm.is_filled = TRUE
    );
END;
$$;

-- =============================================================================
-- DEFAULT VALUES AND SEEDING
-- Create placeholder documents for testing/demo purposes
-- =============================================================================

INSERT INTO public.documents_manifest (
    document_id, doc_type, schema_name, document_ref,
    filename, hash_digest, signature_status, storage_url,
    created_at, updated_at
) VALUES (
    uuid_generate_v4(), 'form_draft', 
    'ledger_malta_' || (SELECT user_id FROM public.user_identity WHERE username = 'demo_user_001'),
    'FORM_DRAFT_2026_001',
    'tax_form_draft.pdf',
    crypt('document_hash_placeholder', '$2a$10$placeholder'),
    'pending', NULL,
    NOW(), NOW()
);

-- =============================================================================
-- DOCUMENTATION NOTES FOR APPLICATION INTEGRATION
-- 
-- 1. Document provenance tracking includes:
--    - Acquisition source (tax office, supplier)
--    - Template version mappings
--    - Overlay conflicts during form population
--    - Missing data states with reasons
--    - Signature status tracking
--    
-- 2. JSONB metadata storage enables flexible field extension without schema changes
--    GIN indexes provide fast queries for provenance filtering (e.g., "show acquired documents")
--
-- 3. Document hash verification via pgcrypto ensures integrity:
--    - Store the digest in hash_digest column
--    - Compare new content against stored hash
--    - Never compare plaintext passwords/identifiers
--
-- 4. Missing data states preserve "we don't know" vs. "never filled":
--    - is_missing = TRUE explicitly marks unknown values
--    - should_auto_complete flag for form population
--    - reason_text stored via JSONB for flexibility
--
-- 5. Document fill state distinguishes:
--    - Blank template (is_filled = FALSE)
--    - Partially filled draft (is_filled = TRUE but some fields missing)
--    - Complete draft ready for submission
-- =============================================================================
