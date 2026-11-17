# Unit Testing Suite (ledger-malta)

## Purpose
Validate pure tax/NI rules, band/minimum/cap boundaries, exact rounding, ledger balancing/posting validation, form transformations, and date-only versus instant helpers. These are isolated determinism tests with independently verified expected values.

## Owner
Backend Developer

## Evidence Requirement
Expected values must come from independently checked rules (not copied from implementation). For each calculation:
- Tax rates: Apply current Malta Direct/Income Tax Act 2026 rates
- NI thresholds: Follow Employment and Income Tax Acts 2015
- Band caps, minimums, rounding: Round to nearest euro for totals

## Example Assertions (PLACEHOLDERS - no implementation exists yet)
```javascript
// Tax calculation example - fixture must be independently verified
const taxRate = applyTaxRule(40000); // Expected: specific rate from verified rules
const expectedTax = 7250; // Only valid if independently checked against tax law
expect(taxRate).toBe(expectedTax);

// Band boundary test
const boundary = 89136.75; // Critical NI threshold value
expect(boundary).toEqual(89136.75); // Independent calculation, not from code

// Round-trip balance check
function calculateBalances(records) {
  const totalDebits = sumBy(records, r => r.amount);
  const totalCredits = sumBy(records, r => -r.amount);
  expect(totalDebits).toEqual(totalCredits).withMessage('Ledger must balance');
}

// Date-only helper tests (Malta fiscal year boundary)
const fyEnd = new Date('2026-12-31');
expect(isDateOnly(fyEnd)).toBe(true);
```

## Fixture Provenance
All numerical values must be verified against:
- Direct.gov.mt tax tables for current year
- Malta Inland Revenue Authority (MARA) NI rates
- Documented business rules in project specifications

**DO NOT extract fixtures from implementation output.** Values must come from independent research or authoritative sources.

## Proportional Testing Policy
This is a unit testing category - proportional coverage is required per rule/operation changed. Heavyweight full-suites are not appropriate for small fixes (typo-only changes require only targeted assertions).

## Test Command
```bash
npm run test:unit -- tests/unit/*  # or jest tests/unit/
```
