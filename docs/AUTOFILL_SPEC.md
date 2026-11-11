# Form population contract

Treat each form mapping as a versioned asset linked to the original PDF SHA-256. `forms_manifest.json` is the current source of downloaded-file metadata.

For every target field define: stable internal key, official label, PDF page/rectangle or verified online field, input source, formatting/rounding rule, condition, validation, and override policy. PDF text anchors use top-left coordinates; PDF drawing coordinates normally use bottom-left. Verify page sizes and rotations before converting.

Source groups: Profile identity/contact/residency identifiers; business/VAT setup; accounting snapshot; tax-basis reconciliation; tax/NI payments; approved credit evidence; required manual personal-return inputs. Missing data remains unresolved, not zero. Do not automatically insert an NI number into a tax-number field or assume the ID and TIN are identical.

Population sequence: verify template/version and eligibility; freeze reviewed inputs; transform and populate; show missing/overridden fields; render/inspect all pages; export draft; save its snapshot and checks. Later source edits mark the draft stale. Preserve originals, references and barcodes; leave signatures blank.

The acceptance tests in the main plan cover arithmetic, account reconciliation, tax-year/form-year mismatches, field-specific rounding, identity matching, draft staleness, UTC/browser display, and tenant isolation.
