'use client'

import { useState, useEffect, useCallback, useMemo } from 'react'

/**
 * Ledger Posting Hook
 * Handles date-only accounting period management and UTC timestamp storage/display
 */

export interface AccountingPeriod {
  startDate: Date
  endDate: Date
  year: number
  month?: number
  daysRemaining: number
  daysPassed: number
}

export interface PostingEntry {
  id: string
  date: Date  // Storage in UTC
  localDate: Date  // Display in browser-local timezone
  description: string
  category: string
  amount: number
  isDebit: boolean
  periodId: string
  postedAt: Date  // Actual posting timestamp in UTC
}

export interface LedgerPostingState {
  currentPeriod: AccountingPeriod | null
  periodChangeReason?: 'monthly' | 'yearly' | 'manual' | undefined
  periods: AccountingPeriod[]
  entries: PostingEntry[]
  nextPeriodDate: Date | null
}

const STORAGE_KEY = 'ledger-posting-entries'
const PERIOD_KEY = 'ledger-current-period-id'

function generateId(): string {
  return Math.random().toString(36).substring(2, 11) + Date.now().toString(36)
}

function parseDate(dateStr: string): Date | null {
  try {
    return new Date(dateStr)
  } catch (e) {
    return null
  }
}

export function useLedgerPosting() {
  const [state, setState] = useState<LedgerPostingState>({
    currentPeriod: null,
    periodChangeReason: undefined,
    periods: [],
    entries: [],
    nextPeriodDate: null,
  })

  // Initialize from localStorage on mount
  useEffect(() => {
    const storedEntries = localStorage.getItem(STORAGE_KEY)
    const storedPeriodId = localStorage.getItem(PERIOD_KEY)

    if (storedEntries && storedPeriodId) {
      try {
        const entries: PostingEntry[] = JSON.parse(storedEntries)
        const periodId = storedPeriodId

        // Initialize current period from stored period data
        setState(prev => ({
          ...prev,
          entries: entries,
          currentPeriod: prev.currentPeriod,  // Keep existing if available
          nextPeriodDate: prev.nextPeriodDate,
        }))
      } catch (e) {
        console.warn('Failed to parse stored ledger data:', e)
      }
    }

    // Set up periodic cleanup - remove entries older than 7 days from storage
    const cleanupTimeout = setTimeout(() => {
      setState(prev => {
        if (!prev.entries.length) return prev
        const now = new Date().getTime()
        const cutoffTime = now - (7 * 24 * 60 * 60 * 1000)
        const recentEntries = prev.entries.filter(entry => entry.postedAt.getTime() >= cutoffTime)
        localStorage.setItem(STORAGE_KEY, JSON.stringify(recentEntries))
        return { ...prev, entries: recentEntries }
      })
    }, 7 * 60 * 1000)

    return () => clearTimeout(cleanupTimeout)

  }, [])

  /**
   * Initialize or get current accounting period
   */
  useEffect(() => {
    const now = new Date()
    const month = now.getMonth() + 1
    const year = now.getFullYear()

    // Try to load stored period
    const storedPeriodId = localStorage.getItem(PERIOD_KEY)
    if (storedPeriodId) {
      const storedEntries: PostingEntry[] | null = JSON.parse(
        localStorage.getItem(STORAGE_KEY) || '[]'
      )
      const existingPeriod = state.periods.find(p => p.year === year && p.month === month) || null
      
      setState(prev => ({
        ...prev,
        currentPeriod: storedEntries && storedEntries.length > 0 ? existingPeriod : {
          year,
          month,
          startDate: new Date(year, month - 1, 1),
          endDate: new Date(year, month, 0),
          daysRemaining: 0,
          daysPassed: new Date(year, month, 0).getTime() + (now.getTime() - new Date(year, month, 0).getTime()),
        },
        nextPeriodDate: storedEntries && storedEntries.length > 0 ? null : null,
      }))
    } else {
      // New period - use current date for display but store in UTC
      setState(prev => ({
        ...prev,
        currentPeriod: {
          year,
          month,
          startDate: new Date(year, month - 1, 1),
          endDate: new Date(year, month, 0),
          daysRemaining: new Date(year, month, 0).getTime() - now.getTime(),
          daysPassed: now.getTime() - new Date(year, month, 1).getTime(),
        },
        nextPeriodDate: null,
      }))
    }

  }, [])

  /**
   * Create a new posting entry with UTC timestamp storage and browser-local display
   */
  const createEntry = useCallback((entryData: Omit<PostingEntry, 'id' | 'periodId' | 'postedAt'>): PostingEntry => {
    // Generate unique ID
    const id = generateId()

    // Get current period
    const currentPeriod = state.currentPeriod
    if (!currentPeriod) return entryData as PostingEntry

    // Calculate days in current period
    const endDate = currentPeriod.endDate.getTime()
    const startOfDay = currentPeriod.startDate.getTime()
    
    // Store date in UTC format (ISO string)
    const utcDateStr = entryData.date.toISOString()  // UTC timestamp for storage
    const localDate = new Date(utcDateStr)  // Browser-local timezone for display

    // Determine posting timestamp (current UTC time)
    const postedAt = new Date().toISOString()

    const baseEntry = { ...entryData, localDate }
    const newEntry: PostingEntry = {
      id,
      date: localDate,  // Display in browser-local timezone (overrides entryData.date)
      localDate,  // Explicitly include localDate for type compliance
      description: baseEntry.description,
      category: baseEntry.category,
      amount: baseEntry.amount,
      isDebit: baseEntry.isDebit,
      periodId: currentPeriod.year.toString() + (currentPeriod.month ? '-' + currentPeriod.month : ''),
      postedAt: new Date(postedAt),  // Convert string to Date
    }

    // Capture current state before calling setState
    const currentEntries = [...state.entries]

    setState(prev => ({
      ...prev,
      entries: [newEntry, ...prev.entries],
    }))

    // Persist to localStorage using captured entries (not prev from setState callback)
    const updatedEntries = [...currentEntries, newEntry]
    localStorage.setItem(STORAGE_KEY, JSON.stringify(updatedEntries))
    localStorage.setItem(PERIOD_KEY, currentPeriod.year.toString() + (currentPeriod.month ? '-' + currentPeriod.month : ''))

    return newEntry

  }, [state.currentPeriod])

  /**
   * Add entry to the ledger
   */
  const addEntry = useCallback((entry: PostingEntry) => {
    setState(prev => ({
      ...prev,
      entries: [entry, ...prev.entries],
    }))
  }, [])

  /**
   * Update an existing entry (with UTC timestamp preservation)
   */
  const updateEntry = useCallback((id: string, updates: Partial<PostingEntry>) => {
    setState(prev => ({
      ...prev,
      entries: prev.entries.map(entry => 
        entry.id === id ? { ...entry, ...updates } : entry
      ),
    }))
  }, [])

  /**
   * Remove an entry
   */
  const removeEntry = useCallback((id: string) => {
    setState(prev => ({
      ...prev,
      entries: prev.entries.filter(entry => entry.id !== id),
    }))
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state.entries.filter(e => e.id !== id)))
  }, [state.entries])

  /**
   * Get period statistics (debounced calculation)
   */
  const getPeriodStats = useCallback((periodId: string): { totalDebits: number; totalCredits: number } => {
    const filteredEntries = state.entries.filter(entry => 
      entry.periodId === periodId
    )
    
    const totalDebits = filteredEntries.reduce((sum, e) => sum + (e.isDebit ? Math.abs(e.amount) : 0), 0)
    const totalCredits = filteredEntries.reduce((sum, e) => sum + (e.isDebit ? 0 : Math.abs(e.amount)), 0)

    return { totalDebits, totalCredits }
  }, [state.entries])

  /**
   * Calculate days remaining in current period
   */
  const calculateDaysRemaining = useCallback(() => {
    const now = new Date()
    const endDate = state.currentPeriod?.endDate || new Date()
    return Math.max(0, Math.ceil((endDate.getTime() - now.getTime()) / (24 * 60 * 60 * 1000)))
  }, [state.currentPeriod])

  /**
   * Calculate days passed in current period
   */
  const calculateDaysPassed = useCallback(() => {
    if (!state.currentPeriod) return 0
    const startOfDay = state.currentPeriod.startDate.getTime()
    const now = new Date().getTime()
    return Math.max(0, Math.floor((now - startOfDay) / (24 * 60 * 60 * 1000)))
  }, [state.currentPeriod])

  return {
    state,
    currentPeriod: state.currentPeriod,
    periods: state.periods,
    entries: state.entries,
    nextPeriodDate: state.nextPeriodDate,
    createEntry,
    addEntry,
    updateEntry,
    removeEntry,
    getPeriodStats,
    calculateDaysRemaining,
    calculateDaysPassed,
  }
}

export default useLedgerPosting
