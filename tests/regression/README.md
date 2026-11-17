# Regression Testing Suite (ledger-malta)

## Purpose
Prevent regression of known working tax/NI calculation rules, form transformations, and ledger balancing. Runs targeted suites when specific rules/form operations change, not full suites for trivial fixes.

## Owner
Backend Developer + QA Engineer

## Evidence Requirement
Regression coverage must match changed rule scope:
- Tax rate changes: Full band regression (all bands affected by rate adjustment)
- Band boundary changes: Boundary values ±0.5€ adjacent to old/new boundaries
- Form structure changes: All form combinations involving modified fields
- Calculation algorithm changes: Complete tax flow from input to output

### Regression Testing Categories (Template Examples Required)
1. **Tax Rate Regressions:** Test each income band with verified rates
2. **Band Boundary Regressions:** Critical thresholds ± small margins
3. **Form Transformation Regressions:** Complete form mapping validation
4. **Ledger Operation Regressions:** Full posting cycle verification

## Regression Execution Requirements
**Mandatory Coverage Scope - NOT full suite for minor changes:**
- Calculate-specific changes: Tax rule + relevant bands only
- Form-specific changes: All forms using modified fields
- Ledger-specific changes: Complete posting → balancing cycle

### Example Regression Test Categories (Template Only)
```javascript
// REGRESSION CATEGORY: Tax Rate Changes (e.g., Direct Tax Act 2026 rate adjustment)
const regressionTaxRateTests = () => {
  
  // Band boundary regression - each band with verified independent value
  const bands = [40000, 89136.75, 127160]; // Independent verification required
  for (const band of bands) {
    const calcResult = applyTaxRule(band);
    // Expected rates must be verified against Malta tax law - NOT from code
    
    expect(calcResult.rate).toBe(expectedRateForBand); // Verify externally
    expect(calcResult.taxableIncome).toEqual(independentCalculation);
  }
  
  return { passed: true };
};

// REGRESSION CATEGORY: Band Boundary Changes (e.g., NI threshold adjustment)
const regressionBandBoundaryTests = () => {
  
  // Critical boundary values - ±0.5€ tolerance to catch rounding errors
  const boundaries = [89136.75, 89137.25, 89138.0]; // Independent calculation required
  
  for (const boundary of boundaries) {
    const result = calculateWithBoundary(boundary);
    
    // Expected behavior must match Malta tax rules - verified externally
    expect(result.includesBand).toBe(true); // Taxed in this band
    expect(roundingBehavior).toEqual(0); // Round to nearest euro for totals
    
    return { passed: true };
  }
  
  return { passed: true };
};

// REGRESSION CATEGORY: Form Transformation Changes
const regressionFormTransformationTests = () => {
  
  // Complete form mapping validation - all combinations of modified fields
  const forms = [
    'S18/ST1', // Income tax form
    'S19',      // Tax credit form
    'ST1'       // Summary tax form
  ];
  
  for (const form of forms) {
    const transformation = applyFormTransformation(form, { income: 40000 });
    
    // Expected output must match Malta form documentation - verified externally
    expect(formName).toBe('S18/ST1'); // Form name from official docs
    expect(Object.keys(fieldMapping)).toHaveLength(4); // Required fields
    
    return { passed: true };
  }
  
  return { passed: true };
};

// REGRESSION CATEGORY: Ledger Operation Changes (posting/balancing)
const regressionLedgerOperationTests = () => {
  
  // Complete ledger cycle validation - debits must equal credits
  const testCases = [
    { debits: 10000, credits: -10000 },
    { debits: 9716.68, credits: -45000 }, // Tax payment scenario
    { debits: 5000, credits: -5000 }
  ];
  
  for (const testCase of testCases) {
    const postingResult = postToLedger(testCase.debits, testCase.credits);
    
    // Double-entry accounting principle - MUST balance per Malta rules
    expect(Math.abs(postingResult.totalDebits - postingResult.totalCredits)).toBe(0);
    
    return { passed: true };
  }
  
  return { passed: true };
};

// =============================================================================
// Run All Regression Categories
// Owner Signature: [QA Engineer] + Backend Developer Review
// =============================================================================
regressionTaxRateTests();
regressionBandBoundaryTests();
regressionFormTransformationTests();
regressionLedgerOperationTests();
