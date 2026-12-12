/**
 * Tax Calculator Type Definitions
 * Defines interfaces for VAT/National Insurance calculations and input validation
 */

// Input types
export interface VatInputData {
  businessName: string
  registeredAddress: string
  postcode: string
  nino?: string
  tfn?: string
}

export interface NiInputData {
  weeklyGrossPay: number
  monthlyGrossPay: number
  employmentStatus: 'employed' | 'self-employed'
}

// Calculation types
export interface VatCalculationResult {
  isVatRegistered: boolean
  vatRegistrationDate?: Date
  ninoFormatValid: boolean
  tfnFormatValid: boolean
  expectedVatRate: number
  estimatedVATDue: number
}

export interface NiCalculationResult {
  primaryThresholdWeekly: number
  secondaryThresholdMonthly: number
  weeklyContribution: number
  monthlyContribution: number
  taxYear: string
  rateClass: string
}

// Alert/Notification types for React components
export type AlertSeverity = 'success' | 'error' | 'info' | 'warning'
export interface AlertData {
  severity: AlertSeverity
  message: string
}

// Form validation types
export type FormValidationError = 'required' | 'invalidFormat' | 'insufficientValue' | 'invalidDate'
export interface ValidationResult<T> {
  valid: boolean
  error?: FormValidationError
  errorMessage?: string
}

// Posting entry type (defined locally since not imported from elsewhere)
export interface PostingEntry {
  id?: string
  type: 'income' | 'expense' | 'asset' | 'liability' | 'equity'
  date: Date
  reference: string
  description: string
  amount: number
  currency: string
  category?: string
}

// Field errors for validation
export interface FieldErrors {
  [key: string]: FormValidationError
}

// Component props
export interface TaxCalculatorProps {
  onCalculateVat: (result: VatCalculationResult) => void
  onCalculateNi: (result: NiCalculationResult) => void
  isLoading?: boolean
  alerts?: AlertData[]
}

export interface LedgerFormProps {
  onPostEntry: (entry: PostingEntry) => void
  onValidateFields: (errors: FieldErrors) => void
  isPosting: boolean
  entries?: PostingEntry[]
}
