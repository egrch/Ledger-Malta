/**
 * Ledger Form Type Definitions
 * Defines interfaces for ledger posting forms and entry validation
 */

// Entry types (matches useLedgerPosting.ts)
export interface PostingEntry {
  id: string
  date: Date  // Storage in UTC, display in browser-local timezone
  localDate: Date  // Display in browser-local timezone
  description: string
  category: string
  amount: number
  isDebit: boolean
  periodId: string
  postedAt: Date  // Actual posting timestamp in UTC
}

// Form input types
export type CategoryOptions = 
  | 'income' 
  | 'expense' 
  | 'adjustment' 
  | 'transfer'
  
export interface LedgerFormInput {
  description: string
  amount: number
  date: Date
  isDebit: boolean
  category: CategoryOptions
}

// Validation error types
export type FieldErrors = {
  description?: string[]
  amount?: string[]
  date?: string[]
  isDebit?: string[]
}

// Form state types
export interface LedgerFormState {
  input: LedgerFormInput | null
  errors: FieldErrors
  isValid: boolean
  isValidated: boolean
  pendingValidation: boolean
}

// Component props
export interface LedgerFormProps {
  onPostEntry: (entry: PostingEntry) => void
  onValidateFields: (errors: FieldErrors) => void
  isPosting: boolean
  entries?: PostingEntry[]
}
