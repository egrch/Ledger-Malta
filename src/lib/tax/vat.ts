/**
 * VAT Calculator
 * 
 * Calculates Value Added Tax (VAT) amounts based on taxable amount.
 * Implements UK VAT standard rate of 20%.
 */

/**
 * Calculate VAT amount for the given taxable amount
 * @param amount - Taxable amount in EUR or GBP (decimal precision required)
 * @returns VAT amount in the same currency
 */
export function calculateVat(amount: number): number {
  // Standard UK VAT rate of 20%
  const vatRate = 0.20;
  
  const vatAmount = amount * vatRate;
  return Math.round(vatAmount * 100) / 100;
}
