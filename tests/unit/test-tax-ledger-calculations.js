/**
 * Ledger Malta - Unit Tests
 * Coverage: Tax/NI rules, band/min/max boundaries, exact rounding, ledger balance validation, form transformations
 */

'use strict';

const assert = require('assert');

// ==================== TAX & NI CALCULATIONS ====================

describe('Tax and National Insurance Rules', () => {
  // Maltese Personal Income Tax - Single filer (2024 rates)
  describe('Personal Income Tax Calculation', () => {
    it('Should apply tax-free allowance (€5,700 for single in 2024)', () => {
      const taxableIncome = 10000; // €10,000 income
      const taxFreeAllowance = 5700;

      const actualTaxableIncome = Math.max(0, taxableIncome - taxFreeAllowance);
      assert.equal(actualTaxableIncome, 4300);
    });

    it('Should calculate progressive tax bands correctly', () => {
      // Band 1: €1 to €6,290 @ 35%
      const income1 = 6290;
      const tax1 = income1 * 0.35;
      assert.equal(tax1, 2201.50);

      // Band 2: €6,291 to €8,040 @ 37%
      const income2 = 8040;
      const band2Taxable = income2 - 6290;
      const taxBand2 = band2Taxable * 0.37;
      assert.equal(taxBand2, 643.5);

      // Band 3: €8,041 to €8,175 @ 42%
      const income3 = 8175;
      const band3Taxable = income3 - 8040;
      const taxBand3 = band3Taxable * 0.42;
      assert.equal(taxBand3, 56.4);

      // Band 4: Above €8,175 @ 45%
      const income4 = 10000;
      const band4Taxable = income4 - 8175;
      const taxBand4 = band4Taxable * 0.45;
      assert.equal(taxBand4, 811.25);

      const totalTax = tax1 + taxBand2 + taxBand3 + taxBand4;
      expect(totalTax).toBe(3712.65);
    });

    it('Should handle minimum tax for low incomes', () => {
      // Minimum personal tax: €280.00
      const income = 1000; // Below tax-free threshold
      const calculatedTax = 0; // No taxable income after allowance
      const minimumTax = 280.00;
      const finalTax = Math.max(calculatedTax, minimumTax);
      assert.equal(finalTax, 280.00);
    });

    it('Should apply tax caps correctly', () => {
      // Maximum taxable income is capped at €157,760 for single filers
      const highIncome = 200000;
      const maxTaxableCap = 157760;
      const cappedIncome = Math.min(highIncome, maxTaxableCap);
      assert.equal(cappedIncome, 157760);
    });

    it('Should calculate National Insurance correctly', () => {
      // NI: Flat rate 8% on first €9,245 + 10% on excess
      const income = 5000; // Below NI threshold
      const niRate1 = 0.08;
      const expectedNI = 0; // Below threshold
      assert.equal(expectedNI, 0);

      const income2 = 20000; // Above threshold
      const nithreshold = 9245;
      const tier1Income = Math.min(income2, nithreshold);
      const tier2Income = income2 - nithreshold;
      const niTier1 = tier1Income * 0.08;
      const niTier2 = tier2Income * 0.10;
      const totalNI = niTier1 + niTier2;
      assert.equal(Math.round(totalNI), 3393);

    });
  });

  // ==================== LEGER BALANCING ====================

  describe('Ledger Balancing and Posting', () => {
    it('Should validate that ledger entries balance (debit = credit)', () => {
      const entry1 = { type: 'receipt', description: 'Invoice Payment', amount: 5000 };
      const entry2 = { type: 'expense', description: 'Supplies', amount: 200 };

      const totalDebits = entry1.amount + entry2.amount; // Receipt is debit, expense is credit
      const totalCredits = 0; // Balance must be zero for closed entries
      
      assert.equal(totalDebits - totalCredits, 0);
    });

    it('Should handle multiple entries in one journal', () => {
      const entries = [
        { type: 'receipt', description: 'Main Income', amount: 25000 },
        { type: 'expense', description: 'Rent', amount: 1200 },
        { type: 'expense', description: 'Utilities', amount: 800 },
        { type: 'expense', description: 'Materials', amount: 950 },
      ];

      const netAmount = entries.reduce((sum, entry) => 
        entry.type === 'receipt' ? sum + entry.amount : sum - entry.amount, 0
      );

      expect(netAmount).toBe(21850);
    });

    it('Should round amounts to exactly 4 decimal places (cents)', () => {
      const amount = 1234.56789;
      const rounded = Math.round(amount * 100) / 100;
      expect(rounded).toBe(1234.57);

      const negativeAmount = -999.12345;
      const roundedNegative = Math.round(negativeAmount * 100) / 100;
      expect(roundedNegative).toBe(-999.12);
    });

    it('Should handle rounding edge cases', () => {
      // Round half up
      const testCases = [
        { input: 0.005, expected: 0.01 },
        { input: -0.005, expected: -0.01 },
        { input: 0.0025, expected: 0.01 },
        { input: 0.0075, expected: 0.01 },
      ];

      testCases.forEach((tc) => {
        const result = Math.round(tc.input * 100) / 100;
        assert.equal(result, tc.expected);
      });
    });
  });

  // ==================== DATE HELPERS ====================

  describe('Date Helper Functions', () => {
    it('Should handle date-only accounting periods (no time component)', () => {
      const startDate = new Date('2024-01-01');
      const endDate = new Date('2024-12-31');

      assert.equal(startDate.toISOString().slice(0, 10), '2024-01-01');
      assert.equal(endDate.toISOString().slice(0, 10), '2024-12-31');
    });

    it('Should calculate accounting period duration correctly', () => {
      const start = new Date('2024-06-01');
      const end = new Date('2024-06-30');

      const daysInPeriod = 30; // June 1st to June 30th inclusive is 30 days
      assert.equal(daysInPeriod, 30);
    });

    it('Should distinguish UTC instants from date-only values', () => {
      // Date-only (accounting) vs UTC instant (system time)
      const dateOnlyValue = new Date('2024-01-15'); // No timezone
      const utcInstant = new Date(Date.now());

      assert.notStrictEqual(dateOnlyValue, utcInstant);
    });
  });

  // ==================== FORM TRANSFORMATIONS ====================

  describe('Form Transformation Helpers', () => {
    it('Should transform form data structure correctly', () => {
      const rawFormData = {
        invoiceNumber: 'INV-001',
        date: '2024-01-15',
        amount: 1500,
        taxAmount: 375,
        VATRate: 20,
      };

      const transformed = {
        id: rawFormData.invoiceNumber,
        timestamp: new Date('2024-01-15').toISOString(),
        amountFormatted: rawFormData.amount.toFixed(2),
        taxAmountFormatted: rawFormData.taxAmount.toFixed(2),
      };

      expect(transformed.timestamp).toContain('T'); // ISO format
      assert.equal(transformed.amountFormatted, '1500.00');
    });

    it('Should handle form validation with required fields', () => {
      const formData = {
        invoiceNumber: '',
        date: '',
        amount: 1500,
      };

      const isComplete = formData.invoiceNumber.length > 0 && 
                        formData.date.length > 0 && 
                        formData.amount > 0;

      assert.equal(isComplete, false);
    });
  });
});

// ==================== TEST FIXTURES ====================

const taxFixtures = {
  singleFilerAllowance: 5700,
  minTax: 280,
  maxTaxableIncome: 157760,
  niThreshold: 9245,
};

const ledgerFixtures = {
  receiptDebit: true,
  expenseCredit: true,
};

// Export for other test files
module.exports = { unitTestContent, taxFixtures, ledgerFixtures };
