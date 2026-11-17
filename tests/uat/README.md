# User Acceptance Testing (UAT) Suite (ledger-malta)

## Purpose
Human-driven validation of ledger entries, tax calculations, form submissions, and reconciliation flows against Malta tax legislation. Requires direct human sign-off; Codex cannot self-certify tax law compliance.

## Owner
QA Engineer + Human Validator (UAT Lead)

## Evidence Requirement
**Mandatory Human Sign-off Required:** Each UAT scenario must include a qualified professional's explicit validation:
- Tax Calculator Operator (tax practitioner or accountant)
- Business Accountant/Lead User

### Validation Checklist Items:
- [ ] Tax calculation matches independent verification
- [ ] NI threshold boundaries tested with real-world examples
- [ ] Band caps and rounding behavior validated
- [ ] Form data accuracy checked against submitted values
- [ ] Ledger reconciliation manual check (debits = credits)
- [ ] Date-only period handling verified for fiscal year-end entries

## UAT Execution Requirements
**Do NOT self-certify - all assertions must be signed off by:**
1. A tax-professional human validator reviews each test scenario
2. Validator records "PASS"/"FAIL" verdict with reasoning
3. Tax law citation required when validating specific calculation rules
4. Qualifications of the UAT lead documented in test case

### Example Human Validation Scenarios (require signature)
```javascript
// SCENARIO: Employment Income > £89,077 boundary
// Validator Required Signature Below
// [Tax Practitioner Name] - [Date] - [Qualification]: 
// "Verified: €X income correctly taxed at Y% under Malta Direct Tax Act"

const scenario = applyTaxRule(40000); // 40k EUR example
// Human signature field required in test record
```

## Test Command
```bash
# UAT requires human validator workflow - execute via:
npm run uat # triggers manual validation workflow
# or directly:
npm run uat <scenario-id>
```

## Proportional Testing Policy
UAT coverage must match behavioral change scope:
- Tax rate changes: Full tax band regression + specific boundary scenarios
- Form field additions: All affected form combinations validated end-to-end
- Calculator corrections: Rule-specific edge cases plus adjacent values

## Notes on Human Validation
This category exists because automated tests cannot:
1. Interpret ambiguous business requirements requiring tax expertise
2. Sign off on legislative compliance (requires qualified professional)
3. Validate real-world scenarios with contextual nuance

All UAT test cases must include placeholder fields for human validator signature and date stamping.
