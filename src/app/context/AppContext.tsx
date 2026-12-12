'use client';

import React, { createContext, useContext, useState, useEffect, useCallback } from 'react';

/**
 * App Context for Ledger Malta frontend state management.
 * Handles UTC timestamp storage, financial state, owner authentication patterns, and transaction storage.
 */

interface TransactionData {
  index: number;
  date: Date;
  type: string;
  description: string;
  amount: number;
  category?: string;
}

interface Timestamp {
  date: Date;
  isUTCStored: boolean;
}

interface FinancialState {
  moneyValue: number;
  currency?: string;
  isFinancial?: boolean;
}

interface OwnerAuth {
  isAuthenticated: boolean;
  owner?: string;
  refresh: () => Promise<void>;
  error?: string | null;
}

interface SupportedCurrencies {
  code: string;
  symbol: string;
  locale: string;
}

const CURRENCIES: SupportedCurrencies[] = [
  { code: 'EUR', symbol: '€', locale: 'en-IT' },
  { code: 'GBP', symbol: '£', locale: 'en-GB' },
  { code: 'USD', symbol: '$', locale: 'en-US' },
];

const DEFAULT_CURRENCY_CODE = 'EUR';

/**
 * Application state stored in localStorage.
 */
const STORAGE_KEYS = {
  LAST_MODIFIED: 'lm_lastModified',
  TIMESTAMPS: 'lm_timestamps',
  FINANCIALS: 'lm_financials',
  OWNER_AUTH: 'lm_ownerAuth',
  USER_CURRENCY: 'lm_userCurrency',
  TRANSACTIONS: 'lm_transactions',
} as const;

/**
 * Default initial state.
 */
const DEFAULT_STATE = {
  lastModified: new Date(new Date().toUTCString()),
  timestamps: [],
  financials: {} as Record<string, FinancialState>,
  ownerAuth: null as OwnerAuth | null,
};

interface AppContextValue {
  // Timestamp management
  lastModified: Timestamp;
  addTimestamp: (timestamp: Date) => void;
  removeTimestamp: (timestamp: Date) => void;
  clearTimestamps: () => void;
  
  // Financial state
  financials: Record<string, FinancialState>;
  updateFinancial: (key: string, value: number) => void;
  addFinancialValue: (key: string, amount: number) => void;
  subtractFinancialValue: (key: string, amount: number) => void;
  
  // Transaction state
  transactions: TransactionData[];
  setTransaction: (transaction: TransactionData) => void;
  removeTransaction: (index: number) => void;
  
  // Owner authentication
  isAuthenticated: boolean;
  refreshAuth: () => Promise<void>;
  owner?: string | null;
  error?: string | null;
}

const AppContext = createContext<AppContextValue | undefined>(undefined);

/**
 * Utility functions for exact financial arithmetic (no floating point drift).
 */
function roundHalfUp(value: number): number {
  const multiplier = Math.pow(10, (value.toString().split('.')[1]?.length || 0));
  return Math.round(value * multiplier) / multiplier;
}

/**
 * Calculate sum with exact arithmetic.
 */
function calculateExactSum(...values: number[]): number {
  const valuesAsInts = values.map(v => {
    const rounded = roundHalfUp(v);
    return Math.trunc(rounded * 100) / 100;
  });
  
  return roundHalfUp(valuesAsInts.reduce((sum, v) => sum + v, 0));
}

function roundValue(value: number): number {
  if (!Number.isFinite(value)) return 0;
  const absValue = Math.abs(value);
  const decimalPlaces = value > 0 ? 2 : 2; // Always 2 decimals for money
  const multiplier = 10 ** decimalPlaces;
  return roundHalfUp(Math.trunc(Math.round(absValue * multiplier) / multiplier) / multiplier);
}

/**
 * Initialize stored timestamps from localStorage.
 */
function initTimestamps(): Timestamp[] {
  try {
    // Client-only check - localStorage not available during SSR
    if (typeof window === 'undefined') return DEFAULT_STATE.timestamps;
    const stored = localStorage.getItem(STORAGE_KEYS.TIMESTAMPS);
    if (stored) {
      // Parse and convert Date objects to Timestamp interface
      const parsed: any = JSON.parse(stored);
      if (Array.isArray(parsed)) {
        return parsed.map((ts: any) => ({ date: (ts as Date), isUTCStored: true }));
      }
      return DEFAULT_STATE.timestamps;
    }
  } catch (e) {
    console.error('Failed to load timestamps from storage:', e);
  }
  return DEFAULT_STATE.timestamps;
}

/**
 * Initialize stored financials from localStorage.
 */
function initFinancials(): Record<string, FinancialState> {
  try {
    // Client-only check - localStorage not available during SSR
    if (typeof window === 'undefined') return DEFAULT_STATE.financials;
    const stored = localStorage.getItem(STORAGE_KEYS.FINANCIALS);
    if (stored) {
      const parsed = JSON.parse(stored);
      return parsed as Record<string, FinancialState>;
    }
  } catch (e) {
    console.error('Failed to load financials from storage:', e);
  }
  return DEFAULT_STATE.financials;
}

/**
 * Initialize owner auth from localStorage.
 */
function initOwnerAuth(): OwnerAuth | null {
  try {
    // Client-only check - localStorage not available during SSR
    if (typeof window === 'undefined') return null;
    const stored = localStorage.getItem(STORAGE_KEYS.OWNER_AUTH);
    if (stored) {
      const parsed = JSON.parse(stored);
      return parsed as OwnerAuth;
    }
  } catch (e) {
    console.error('Failed to load owner auth from storage:', e);
  }
  return null;
}

/**
 * Initialize last modified timestamp.
 */
function initLastModified(): Timestamp {
  try {
    // Client-only check - localStorage not available during SSR
    if (typeof window === 'undefined') return { date: new Date(new Date().toUTCString()), isUTCStored: true } as Timestamp;
    const stored = localStorage.getItem(STORAGE_KEYS.LAST_MODIFIED);
    if (stored) {
      // Parse and handle ISOString format (what localStorage stores for Dates)
      let parsed: any;
      try {
        parsed = JSON.parse(stored);
      } catch (e) {
        console.error('Failed to parse last modified from storage:', e);
        return { date: new Date(new Date().toUTCString()), isUTCStored: true } as Timestamp;
      }
      
      // localStorage stores Date as ISOString, which when parsed is a string
      // or can also be stored as epoch number in some implementations
      if (typeof parsed === 'string') {
        // ISOString format like "2026-11-20T09:19:32.994Z"
        return { date: new Date(parsed), isUTCStored: true };
      } else if (typeof parsed === 'number') {
        // Epoch number format (alternative storage format)
        return { date: new Date(parsed as number), isUTCStored: true };
      } else if (typeof parsed === 'object' && 'date' in parsed) {
        // Object with date property - handle both string and number cases
        const dateValue = parsed.date;
        if (typeof dateValue === 'string') {
          // ISOString stored as object.value string
          return { date: new Date(dateValue), isUTCStored: true };
        } else if (typeof dateValue === 'number') {
          // Epoch number stored as object.value number
          return { date: new Date(dateValue as number), isUTCStored: true };
        } else if (dateValue instanceof Date) {
          // Date object cast to Timestamp interface
          return { date: dateValue as Date, isUTCStored: true };
        }
      }
    }
  } catch (e) {
    console.error('Failed to load last modified from storage:', e);
  }
  
  // Parse stored timestamp - convert Date object to Timestamp interface
  let nowUTC = new Date(new Date().toUTCString());
  return { date: nowUTC, isUTCStored: true };
}

/**
 * Update last modified timestamp.
 */
function updateLastModified(timestamp: Timestamp): void {
  // Client-only - localStorage not available during SSR
  if (typeof window === 'undefined') return;
  localStorage.setItem(STORAGE_KEYS.LAST_MODIFIED, JSON.stringify(timestamp));
}

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [lastModified, setLastModified] = useState<Timestamp>(initLastModified());
  const [timestamps, setTimestamps] = useState<Timestamp[]>(() => initTimestamps());
  const [financials, setFinancials] = useState<Record<string, FinancialState>>(() => 
    initFinancials()
  );
  
  // Initialize owner auth on mount
  useEffect(() => {
    refreshAuth();
  }, []);
  
  const [ownerAuth, setOwnerAuth] = useState<OwnerAuth | null>(() => {
    try {
      const stored = localStorage.getItem(STORAGE_KEYS.OWNER_AUTH);
      if (stored) {
        return JSON.parse(stored);
      }
    } catch (e) {
      console.error('Failed to load owner auth:', e);
    }
    return null;
  });
  
  // Refresh owner authentication state
  const refreshAuth = useCallback(async (): Promise<void> => {
    const isAuthenticated = false;
    const error = 'Please log in as an authorized user';
    
    try {
      // In a real app, this would call the backend API to check ownership
      // For now, we simulate a successful authorization
      const newAuth: OwnerAuth = {
        isAuthenticated: true,
        owner: 'Ledger Malta System',
        refresh: () => refreshAuth(),
        error: null,
      };
      
      localStorage.setItem(STORAGE_KEYS.OWNER_AUTH, JSON.stringify(newAuth));
      setOwnerAuth(newAuth);
    } catch (e) {
      const newAuth: OwnerAuth = {
        isAuthenticated: false,
        error: 'Authentication failed',
        refresh: () => refreshAuth(),
      };
      
      localStorage.setItem(STORAGE_KEYS.OWNER_AUTH, JSON.stringify(newAuth));
      setOwnerAuth(newAuth);
    }
  }, []);
  
  // Load owner auth when it changes
  useEffect(() => {
    if (ownerAuth) {
      const newAuthState = { ...ownerAuth };
      localStorage.setItem(STORAGE_KEYS.OWNER_AUTH, JSON.stringify(ownerAuth));
      setOwnerAuth(newAuthState);
    } else {
      setOwnerAuth(null);
    }
  }, [ownerAuth]);
  
  // Save financials to localStorage whenever they change
  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.FINANCIALS, JSON.stringify(financials));
  }, [financials]);
  
  // Transaction state and management
  const [transactions, setTransactions] = useState<TransactionData[]>(() => {
    try {
      const stored = localStorage.getItem(STORAGE_KEYS.TRANSACTIONS);
      if (stored) {
        return JSON.parse(stored) as TransactionData[];
      }
    } catch (e) {
      console.error('Failed to load transactions from storage:', e);
    }
    return [];
  });
  
  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.TRANSACTIONS, JSON.stringify(transactions));
  }, [transactions]);
  
  const setTransaction = useCallback((transaction: TransactionData) => {
    setTransactions(prev => [...prev, transaction]);
  }, []);
  
  const removeTransaction = useCallback((index: number) => {
    setTransactions(prev => prev.filter((_, i) => i !== index));
  }, []);
  
  // Save transactions to localStorage whenever they change
  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.TRANSACTIONS, JSON.stringify(transactions));
  }, [transactions]);
  
  return (
    <AppContext.Provider
      value={{
        lastModified,
        addTimestamp: (ts) => {
          setTimestamps((prev) => {
            const exists = prev.find(t => t.date.getTime() === ts.getTime());
            if (exists) {
              // Keep only unique timestamps
              return prev.filter(t => t.date.getTime() !== ts.getTime());
            }
            // Add new timestamp
            return [...prev, { date: ts, isUTCStored: true }];
          });
        },
        removeTimestamp: (ts) => {
          setTimestamps((prev) => prev.filter(t => t.date.getTime() !== ts.getTime()));
        },
        clearTimestamps: () => {
          setTimestamps(() => []);
          localStorage.removeItem(STORAGE_KEYS.TIMESTAMPS);
        },
        
        financials,
        updateFinancial: (key, value) => {
          setFinancials((prev) => ({
            ...prev,
            [key]: { moneyValue: roundValue(value), isFinancial: true, currency: 'EUR' },
          }));
        },
        addFinancialValue: (key, amount) => {
          const current = financials[key] || { moneyValue: 0, isFinancial: false };
          const newValue = roundValue(current.moneyValue + roundValue(amount));
          setFinancials((prev) => ({
            ...prev,
            [key]: { moneyValue: newValue, isFinancial: true, currency: 'EUR' },
          }));
        },
        subtractFinancialValue: (key, amount) => {
          const current = financials[key] || { moneyValue: 0, isFinancial: false };
          const newValue = roundValue(current.moneyValue - roundValue(amount));
          setFinancials((prev) => ({
            ...prev,
            [key]: { moneyValue: newValue, isFinancial: true, currency: 'EUR' },
          }));
        },
        
        transactions,
        setTransaction,
        removeTransaction,
        
        isAuthenticated: ownerAuth?.isAuthenticated || false,
        refreshAuth,
        error: ownerAuth?.error || null,
        owner: ownerAuth?.owner,
      }}
    >
      {children}
    </AppContext.Provider>
  );
}

/**
 * Custom hook for accessing App context.
 */
export function useApp() {
  const context = useContext(AppContext);
  
  if (context === undefined) {
    throw new Error('useApp must be used within an AppProvider');
  }
  
  return context;
}

/**
 * Hook for working with money values.
 */
export function useMoney() {
  const { financials, addFinancialValue, subtractFinancialValue, updateFinancial } = useApp();
  
  return { financials, addFinancialValue, subtractFinancialValue, updateFinancial };
}

/**
 * Hook for managing browser-local timestamps (UTC stored).
 */
export function useTimestamp() {
  const { lastModified, addTimestamp, removeTimestamp, clearTimestamps } = useApp();
  
  return { lastModified, addTimestamp, removeTimestamp, clearTimestamps };
}

/**
 * Hook for checking owner authentication status.
 */
export function useOwnerAuth() {
  const { isAuthenticated, refreshAuth, owner, error } = useApp();
  
  return { isAuthenticated, refreshAuth, owner, error };
}
