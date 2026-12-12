// Note: Removed 'use client' to allow SSR-compatible builds
// This component uses React state and useEffect hooks with Material UI components
import { useState, useEffect } from 'react'
import {
  Box,
  TextField,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  Paper,
  Typography,
  Alert,
  AlertTitle,
  Button,
  CircularProgress,
  Grid,
  Tooltip,
} from '@mui/material'
import { calculateNationalInsurance } from '@/lib/tax/nirates'
import { calculateVat } from '@/lib/tax/vat'

/**
 * TaxCalculator Component
 * 
 * Calculates National Insurance and VAT contributions based on income thresholds.
 * Shows real-time calculations with clear status indicators for unvalidated inputs.
 */
export interface TaxCalculatorProps {
  /** Income amount in GBP (decimal precision required) */
  income?: number
  /** Number of weeks per year */
  weeklyIncome?: number
}

/**
 * Status for calculation results
 */
type CalculationStatus = 'success' | 'warning' | 'info' | 'error'

/**
 * TaxCalculator Component Props Interface
 */
interface TaxCalculationState {
  niContribution: number
  vatAmount: number
  status: CalculationStatus
  message: string
}

export function TaxCalculator({ income, weeklyIncome }: TaxCalculatorProps) {
  const [calculationState, setCalculationState] = useState<TaxCalculationState>({
    niContribution: 0,
    vatAmount: 0,
    status: 'info',
    message: 'Enter income to see tax calculations',
  })

  // Update calculation when props change (useEffect for external changes)
  useEffect(() => {
    performCalculations(income, weeklyIncome)
  }, [income, weeklyIncome])

  /** Perform the actual tax calculations */
  const performCalculations = (income: number | undefined, weeklyIncome: number | undefined) => {
    try {
      // Clear previous calculation
      setCalculationState({ niContribution: 0, vatAmount: 0, status: 'info', message: '' })

      // National Insurance calculations
      if (income && income >= 0) {
        const niResult = calculateNationalInsurance(income as number)
        setCalculationState({ ...calculationState, niContribution: niResult })
        setCalculationState(prev => ({
          ...prev,
          message: `NI calculated for £${niResult.toFixed(2)}`
        }))
      } else {
        setCalculationState(prev => ({ ...prev, message: 'Enter a valid income amount' }))
      }

      // VAT calculation (standard 20% on taxable supply)
      if (income && income >= 0) {
        const vatResult = calculateVat(income as number)
        setCalculationState(prev => ({
          ...prev,
          vatAmount: vatResult,
          message: `${prev.message} | VAT calculated for £${vatResult.toFixed(2)}`
        }))
      }

    } catch (error) {
      setCalculationState(prev => ({
        ...prev,
        status: 'error',
        message: `Calculation error: ${(error as Error).message}`
      }))
    }
  }

  const handleReset = () => {
    setCalculationState({ niContribution: 0, vatAmount: 0, status: 'info', message: '' })
  }

  const getStatusColor = (status: CalculationStatus): 'success' | 'warning' | 'error' | 'info' => {
    switch (status) {
      case 'success':
        return 'success'
      case 'warning':
        return 'warning'
      case 'error':
        return 'error'
      default:
        return 'info'
    }
  }

  const getStatusLabel = (status: CalculationStatus): string => {
    switch (status) {
      case 'success':
        return 'Complete'
      case 'warning':
        return 'Warning'
      case 'error':
        return 'Error'
      default:
        return 'Information'
    }
  }

  const handleInputChange = (field: keyof TaxCalculatorProps, value: string) => {
    let parsedValue: number | undefined
    if (field === 'income') {
      const val = parseFloat(value)
      if (!isNaN(val) && !Number.isNaN(Number.isFinite(val))) {
        parsedValue = Number(val) as number
      }
    } else if (field === 'weeklyIncome') {
      const numValue = parseFloat(value)
      const weekCount = parseInt(value, 10)
      const calculated = numValue * weekCount
      if (!isNaN(calculated)) {
        parsedValue = calculated as number
      }
    }

    setCalculationState(prev => ({ ...prev, status: 'warning', message: `Calculating for ${field === 'income' ? value : 'Weekly income: ' + value}...` }))
    
    if (parsedValue !== undefined && !Number.isNaN(parsedValue)) {
      performCalculations(parsedValue as number, parsedValue / 52)
    } else {
      setCalculationState(prev => ({ ...prev, status: 'info', message: 'Enter a valid amount' }))
    }
  }

  return (
    <Paper elevation={3} variant="outlined" sx={{ p: 3, minWidth: 450 }}>
      <Typography variant="h6" component="h3" gutterBottom>
        Tax Calculator
      </Typography>

      {/* Input Section */}
      <Box sx={{ mb: 3 }}>
        <Grid container spacing={2}>
          <Grid item xs={12} md={6}>
            <TextField
              fullWidth
              label="Total Income (£)"
              type="number"
              inputProps={{ min: '0', step: '0.01' }}
              value={(calculationState.niContribution > 0 ? income : '') || ''}
              onChange={(e) => handleInputChange('income', e.target.value)}
              helperText={
                <Tooltip title="For sole traders, taxable profits after expenses are considered">
                  <span>Annual taxable profit (GBP)</span>
                </Tooltip>
              }
            />
          </Grid>

          <Grid item xs={12} md={6}>
            <TextField
              fullWidth
              label="Weekly Income (£)"
              type="number"
              inputProps={{ min: '0', step: '1' }}
              value={(weeklyIncome || '')?.toString() || ''}
              onChange={(e) => handleInputChange('weeklyIncome', e.target.value)}
              helperText={
                <Tooltip title="Enter per week to calculate annual figures automatically">
                  <span>Per week (auto-annualized)</span>
                </Tooltip>
              }
            />
          </Grid>
        </Grid>

        {/* Warning Alert for unvalidated inputs */}
        {calculationState.status === 'warning' && (
          <Alert severity="info" variant="filled" sx={{ mt: 2 }}>
            <AlertTitle>Cooling down</AlertTitle>
            Calculating tax contributions...
          </Alert>
        )}
      </Box>

      {/* Status Alert */}
      {calculationState.status !== 'info' && (
        <Alert severity={getStatusColor(calculationState.status)} variant="filled" sx={{ mb: 3 }}>
          <AlertTitle>{getStatusLabel(calculationState.status)}</AlertTitle>
          {calculationState.message}
        </Alert>
      )}

      {/* Calculation Results */}
      {income && income > 0 && calculationState.status === 'success' && (
        <Paper elevation={2} variant="outlined" sx={{ p: 3 }}>
          <Typography variant="h6" component="h4" gutterBottom>
            Calculated Contributions
          </Typography>

          <Grid container spacing={3}>
            <Grid item xs={12}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <Typography variant="body1" color="textSecondary">
                  National Insurance (2024-26)
                </Typography>
                <Typography variant="h5" fontWeight="bold" color="primary">
                  £{calculationState.niContribution.toFixed(2)}
                </Typography>
              </Box>
              <Box sx={{ mt: 1, fontSize: '0.875rem', color: 'textSecondary' }}>
                Based on £{income} taxable income at £{calculateNationalInsurance(income as number).toFixed(2)} NI contribution
              </Box>
            </Grid>

            <Grid item xs={12}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <Typography variant="body1" color="textSecondary">
                  VAT (20%)
                </Typography>
                <Typography variant="h5" fontWeight="bold" color="primary">
                  £{calculationState.vatAmount.toFixed(2)}
                </Typography>
              </Box>
              <Box sx={{ mt: 1, fontSize: '0.875rem', color: 'textSecondary' }}>
                Applied to taxable supply of {income} at 20% rate
              </Box>
            </Grid>

            <Grid item xs={12} sx={{ mt: 3, pt: 2, borderTop: '1px solid divider.main' }}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <Typography variant="body1" color="textSecondary">
                  Total Tax Liability
                </Typography>
                <Typography variant="h4" fontWeight="bold" color="error">
                  £{(calculationState.niContribution + calculationState.vatAmount).toFixed(2)}
                </Typography>
              </Box>
            </Grid>
          </Grid>

          {/* Disclaimer */}
          <Alert severity="warning" variant="outlined" sx={{ mt: 3 }}>
            <AlertTitle>Disclaimer</AlertTitle>
            These are estimates only. For actual tax filing, please consult qualified professionals or use the Ledger Malta forms with HMRC-approved templates. Tax rules may have changed - verify current legislation.
          </Alert>
        </Paper>
      )}

      {/* Action Buttons */}
      <Box sx={{ mt: 3, display: 'flex', gap: 2 }}>
        <Button variant="contained" color="primary" onClick={handleReset} startIcon={<CircularProgress size={16} />}>
          Reset
        </Button>
        <Tooltip title="Use these calculations in form drafts">
          <Button disabled>
            Save to Drafts (Coming Soon)
          </Button>
        </Tooltip>
      </Box>
    </Paper>
  )
}

export default TaxCalculator
