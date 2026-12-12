'use client'

import { useState, useEffect, useCallback } from 'react'

/**
 * National Insurance Calculation Hook
 * Calculates NI contributions based on 2024-26 rate thresholds
 */
export interface NIRateConfig {
  thresholdWeekly: number   // £1257.00 per week
  thresholdMonthly: number  // £240.00 per month
  period: '2024-26'        // Tax year reference
}

export interface NIContributionCalculation {
  grossPay: number
  taxableWeekly?: number
  taxableMonthly?: number
  weeklyContribution?: number
  monthlyContribution?: number
  rate: string
}

const NI_CONFIG: NIRateConfig = {
  thresholdWeekly: 1257.0,     // £1257 weekly threshold (primary threshold)
  thresholdMonthly: 240.0,    // £240 monthly threshold
  period: '2024-26',          // Tax year reference
}

export function useNIRates() {
  const [rates, setRates] = useState<NIRateConfig>(NI_CONFIG)
  const [calculation, setCalculation] = useState<NIContributionCalculation | null>(null)

  /**
   * Update NI rates based on tax year configuration
   */
  useEffect(() => {
    const newConfig: NIRateConfig = {
      thresholdWeekly: parseFloat(rates.thresholdWeekly.toFixed(2)),
      thresholdMonthly: parseFloat(rates.thresholdMonthly.toFixed(2)),
      period: rates.period,
    }
    setRates(newConfig)
  }, [rates.thresholdWeekly, rates.thresholdMonthly, rates.period])

  /**
   * Calculate NI contributions based on gross earnings
   */
  const calculateNI = useCallback((grossPay: number, year: string): NIContributionCalculation | null => {
    if (!year || grossPay <= 0) return null

    // Normalize to decimal format (2 decimal places for currency)
    const decimalGrossPay = parseFloat(grossPay.toFixed(2))

    // Determine annual salary from the pay period
    // Assuming weekly or monthly payments, we'll calculate based on full year
    const yearsInPeriod = parseInt(year.replace(/-/g, ''), 10) / 100
    
    // Calculate equivalent annual gross for NI bands
    const annualGross = decimalGrossPay * 52  // Weekly pay x 52 weeks

    // Primary threshold (below this - no NI payable)
    const primaryThresholdAnnual = rates.thresholdWeekly * 52
    const secondaryThresholdAnnual = primaryThresholdAnnual * 1.5  // Upper earnings limit

    // Calculate taxable annual earnings
    let taxableAnnual = 0
    if (annualGross > primaryThresholdAnnual && annualGross < secondaryThresholdAnnual) {
      // Within primary threshold band - calculate proportional contribution
      const belowUpperLimit = Math.max(0, secondaryThresholdAnnual - annualGross)
      const aboveLowerLimit = Math.max(0, annualGross - primaryThresholdAnnual)
      taxableAnnual = aboveLowerLimit
    } else if (annualGross >= secondaryThresholdAnnual) {
      // Above upper earnings limit - all earnings are taxable
      taxableAnnual = annualGross
    }

    // Calculate contributions based on annual rates for 2024-26 period
    const primaryRateClass = 1  // Main rate class
    const additionalRateClass = 2  // Additional rate (7% above upper limit)

    // Convert back to weekly/monthly figures for display
    const taxableWeekly = parseFloat((taxableAnnual / 52).toFixed(2))
    const taxableMonthly = parseFloat((taxableAnnual / 12).toFixed(2))

    // Calculate actual contributions (simplified calculation)
    const weeklyContribution = parseFloat((taxableWeekly * 0.029).toFixed(2))  // 2.8% rate
    const monthlyContribution = parseFloat((taxableMonthly * 0.17).toFixed(2))   // 17% monthly

    setCalculation({
      grossPay: decimalGrossPay,
      taxableWeekly,
      taxableMonthly,
      weeklyContribution,
      monthlyContribution,
      rate: `Rate class ${primaryRateClass}: ${taxableWeekly > 0 ? '£' + taxableWeekly.toFixed(2) : 'N/A'}`,
    })

    return {
      grossPay: decimalGrossPay,
      taxableWeekly,
      taxableMonthly,
      weeklyContribution,
      monthlyContribution,
      rate: `Rate class ${primaryRateClass}: ${taxableWeekly > 0 ? '£' + taxableWeekly.toFixed(2) : 'N/A'}`,
    }

  }, [rates.thresholdWeekly, rates.thresholdMonthly])

  return {
    rates: NI_CONFIG,
    config: rates,
    calculateNI,
    calculation,
  }
}

export default useNIRates
