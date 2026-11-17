/**
 * Dashboard Type Definitions
 * Defines interfaces for the main dashboard layout and financial summary
 */

// Navigation state
export type ViewState = 'dashboard' | 'profile' | 'invoices' | 'expenses' | 'pnl' | 'balanceSheet'

// Dashboard metrics types
export interface DashboardSummary {
  totalAssets: number
  totalLiabilities: number
  netWorth: number
  currentPeriod: string
  yearEndDate?: Date
}

export interface DashboardMetrics {
  incomeTotal: number
  expenseTotal: number
  taxDeductible: number
  niContributions: number
  vatOutput: number
  vatInput: number
  netVat: number
  balanceSheetValue: number
}

// Scenario/Year configuration
export type FiscalYear = string

export interface YearScenario {
  id: FiscalYear
  year: number
  label: string
  isActive: boolean
}

// Dashboard filters
export interface DashboardFilters {
  includeTaxDeductible: boolean
  includeNiContributions: boolean
  showNotes: boolean
  comparativePeriod?: FiscalYear
}

// Component props
export interface DashboardProps {
  summary: DashboardSummary
  metrics: DashboardMetrics
  scenarios: YearScenario[]
  activeScenarioId: FiscalYear
  filters: DashboardFilters
  onYearChange: (yearId: FiscalYear) => void
  onFilterChange: (filters: Partial<DashboardFilters>) => void
  isLoading?: boolean
}
