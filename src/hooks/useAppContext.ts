// Ledger Malta - App Context Hooks Wrapper
// Provides individual hook exports for component use

import { useApp, useMoney, useTimestamp, useOwnerAuth } from '../app/context/AppContext';

/**
 * Main useAppContext hook that combines all available hooks.
 * Used in Dashboard and other main pages.
 */
export function useAppContext() {
  const app = useApp();
  const money = useMoney();
  const timestamp = useTimestamp();
  const ownerAuth = useOwnerAuth();

  return {
    // Authentication
    isAuthenticated: ownerAuth.isAuthenticated,
    refresh: async () => await ownerAuth.refreshAuth(),
    error: ownerAuth.error,
    
    // Financial state (from useMoney)
    financials: money.financials,
    addFinancialValue: money.addFinancialValue,
    subtractFinancialValue: money.subtractFinancialValue,
    updateFinancial: money.updateFinancial,
    
    // Transaction state (from useApp)
    transactions: app.transactions,
    setTransaction: app.setTransaction,
    removeTransaction: app.removeTransaction,
    
    // Timestamp management (from useTimestamp)
    lastModified: timestamp.lastModified,
    addTimestamp: timestamp.addTimestamp,
    removeTimestamp: timestamp.removeTimestamp,
  };
}

// Export default for component imports like `import useAppContext from '../hooks/useAppContext'`
export default useAppContext;
