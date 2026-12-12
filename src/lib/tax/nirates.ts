/**
 * National Insurance Calculator
 * 
 * Calculates UK National Insurance contributions based on income thresholds.
 * This implements simplified NI calculation logic as a native TypeScript module.
 */

/**
 * Calculate National Insurance contribution for the given income amount
 * @param income - Income amount in GBP (decimal precision required)
 * @returns National Insurance contribution amount
 */
export function calculateNationalInsurance(income: number): number {
  const weeklyIncome = income / 52;
  
  // NI Lower Earnings Limit (£123 per week for tax year 2026/27)
  const lowerLimit = 123;
  
  // Primary threshold (£123 per week, £6396 per annum)
  const primaryThreshold = 123 * 52;
  
  // Additional threshold (£514 per week, £26,832 per annum)
  const additionalThreshold = 514;
  
  // NI Threshold (£123 per week) - below this no NI is payable
  if (weeklyIncome <= lowerLimit) {
    return 0;
  }
  
  let niContribution = 0;
  
  // Calculate contribution between primary and additional thresholds at 2%
  const incomeBetweenThresholds = Math.max(
    0,
    weeklyIncome - primaryThreshold
  );
  niContribution += incomeBetweenThresholds * 0.02;
  
  // Calculate excess over additional threshold at 2% (for higher earners)
  if (weeklyIncome > additionalThreshold) {
    const excess = weeklyIncome - additionalThreshold;
    niContribution += excess * 0.02;
  }
  
  return Math.round(niContribution * 100) / 100;
}
