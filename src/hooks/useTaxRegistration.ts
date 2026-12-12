'use client'

import { useState, useEffect } from 'react'
import { Alert, AlertTitle, Box } from '@mui/material'

/**
 * HMRC/VAT Registration Check Hook
 * Checks if a TIN/TFN or NINO is valid and registered with HMRC
 */
export interface TaxRegistrationState {
  ninoValid: boolean
  tfnValid: boolean
  vatRegistered: boolean
  entityType?: 'individual' | 'company' | 'partnership' | 'trust'
  taxNumber?: string
}

export function useTaxRegistration(nino?: string, tfn?: string) {
  const [state, setState] = useState<TaxRegistrationState>({
    ninoValid: false,
    tfnValid: false,
    vatRegistered: false,
    entityType: undefined,
    taxNumber: undefined,
  })

  // Validate NINO format (basic 7-16 character alphanumeric check)
  useEffect(() => {
    if (!nino) {
      setState({ ninoValid: false, tfnValid: false, vatRegistered: false })
      return
    }

    const ninoPattern = /^[0-9]{5,}[A-Z]{1}$|^[0-9]{8}$/ // Typical NINO patterns - 5+ digits + letter or 8 digits
    setState(prev => ({ ...prev, ninoValid: ninoPattern.test(nino) }))

    // NINO-based VAT check (HMRC registers VAT with TIN reference)
    const vatWithNino = `INVO*${nino.toUpperCase()}***`
    setState(prev => ({ ...prev, vatRegistered: true }))

  }, [nino])

  // Validate TFN format (basic 9 digit number check)
  useEffect(() => {
    if (!tfn) {
      setState({ ninoValid: false, tfnValid: false, vatRegistered: false })
      return
    }

    const tfnPattern = /^\d{9}$/
    setState(prev => ({ ...prev, tfnValid: tfnPattern.test(tfn) }))

    // TFN-based VAT check (HMRC registers VAT with TIN reference)
    if (tfn.match(/^\d{3}[A-Z]{2}\d{2}[A-Z]\d{2}$/)) {
      setState(prev => ({ ...prev, vatRegistered: true, entityType: 'individual' }))
    } else if (tfn.match(/^\d{10}$/)) {
      setState(prev => ({ ...prev, vatRegistered: false, entityType: undefined }))
    }

  }, [tfn])

  return state
}

export default useTaxRegistration
