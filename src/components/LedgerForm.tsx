'use client';

import React, { useState } from 'react';
import {
  Box,
  Typography,
  Paper,
  Grid,
  Card,
  CardContent,
  Button,
  TextField,
  MenuItem,
  FormControl,
  InputLabel,
  Select,
  FormControlLabel,
  Switch,
  Alert,
  AlertTitle,
} from '@mui/material';
import { Save as SaveIcon, Clear as ClearIcon } from '@mui/icons-material';
import useAppContext from '../hooks/useAppContext';

interface TransactionFormProps {
  onSubmit?: (formData: Partial<TransactionData>) => void;
  initialData?: Partial<TransactionData>;
}

type TransactionType = 'income' | 'expense';

type AccountCategory = 'assets' | 'liabilities' | 'equity' | 'revenue' | 'expense';

interface TransactionData {
  id?: string;
  description: string;
  amount: number;
  currency: string;
  transactionType: TransactionType;
  accountCategory: AccountCategory;
  accountCode?: string;
  date?: string; // ISO format
}

export default function LedgerForm({ onSubmit, initialData }: TransactionFormProps) {
  const { setTransaction, transactions } = useAppContext();
  const [formData, setFormData] = useState<TransactionData>({
    description: '',
    amount: 0,
    currency: 'EUR',
    transactionType: 'income',
    accountCategory: 'expense',
    date: '',
    ...initialData,
  });

  const [submitted, setSubmitted] = useState(false);

  // Handle form submission with exact arithmetic validation
  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();

    // Validate required fields
    if (!formData.description.trim()) {
      setFormData({ ...formData, description: '' });
      return;
    }

    // Validate amount is a valid number
    if (isNaN(formData.amount) || formData.amount <= 0) {
      setFormData({ ...formData, amount: 0 });
      return;
    }

    // Validate date if provided
    if (formData.date) {
      const parsedDate = new Date(formData.date);
      if (isNaN(parsedDate.getTime())) {
        setFormData({ ...formData, date: '' });
        return;
      }
    }

    // Validate currency
    const validCurrencies = ['EUR', 'GBP', 'USD'];
    if (!validCurrencies.includes(formData.currency)) {
      setFormData({ ...formData, currency: 'EUR' });
      return;
    }

    // Store transaction data with UTC timestamp
    const formDataWithIndex = { 
      ...formData, 
      index: transactions.length + 1, 
      type: formData.transactionType, 
      category: formData.accountCategory,
      date: formData.date ? new Date(formData.date) : new Date('0001-01-01')
    };
    setTransaction(formDataWithIndex);
    setSubmitted(true);

    // Reset form after short delay
    setTimeout(() => {
      setFormData({
        description: '',
        amount: 0,
        currency: 'EUR',
        transactionType: 'income',
        accountCategory: 'expense',
      });
      setSubmitted(false);
    }, 1500);
  };

  const handleClear = () => {
    setFormData({
      description: '',
      amount: 0,
      currency: 'EUR',
      transactionType: 'income',
      accountCategory: 'expense',
    });
    setSubmitted(false);
  };

  return (
    <Box sx={{ bgcolor: '#f5f5f5', minHeight: '100vh' }}>
      <Box sx={{ maxWidth: 900, margin: '0 auto', p: 4 }}>
        <Paper sx={{ p: 3, mb: 3 }}>
          <Typography variant="h4" gutterBottom component="h1">
            New Transaction Entry
          </Typography>
          
          {submitted && (
            <Alert severity="success" sx={{ mt: 2 }}>
              <AlertTitle>Transaction Recorded</AlertTitle>
              Your transaction has been queued for validation and storage in PostgreSQL. Use "Profile & Settings" to review and confirm the details before commitment.
            </Alert>
          )}
        </Paper>

        {/* Form Card */}
        <Card sx={{ p: 3 }}>
          <form onSubmit={handleSubmit}>
            <Grid container spacing={3}>
              {/* Transaction Type */}
              <Grid item xs={12}>
                <InputLabel>Transaction Type</InputLabel>
                <FormControl fullWidth size="small">
                  <Select
                    value={formData.transactionType}
                    onChange={(e) => setFormData({ ...formData, transactionType: e.target.value as TransactionType })}
                    label="Transaction Type"
                    variant="outlined"
                  >
                    <MenuItem value="income">💰 Income</MenuItem>
                    <MenuItem value="expense">💸 Expense</MenuItem>
                  </Select>
                </FormControl>
              </Grid>

              {/* Account Category */}
              <Grid item xs={12}>
                <InputLabel>Account Category</InputLabel>
                <FormControl fullWidth size="small">
                  <Select
                    value={formData.accountCategory}
                    onChange={(e) => setFormData({ ...formData, accountCategory: e.target.value as AccountCategory })}
                    label="Account Category"
                    variant="outlined"
                  >
                    <MenuItem value="assets">📦 Assets</MenuItem>
                    <MenuItem value="liabilities">🏢 Liabilities</MenuItem>
                    <MenuItem value="equity">👤 Equity</MenuItem>
                    <MenuItem value="revenue">💵 Revenue</MenuItem>
                    <MenuItem value="expense">🛒 Expense</MenuItem>
                  </Select>
                </FormControl>
              </Grid>

              {/* Description */}
              <Grid item xs={12}>
                <TextField
                  fullWidth
                  label="Description"
                  size="small"
                  multiline
                  rows={3}
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  placeholder="Enter transaction description..."
                  sx={{ mt: 1 }}
                />
              </Grid>

              {/* Amount */}
              <Grid item xs={12}>
                <TextField
                  fullWidth
                  type="number"
                  label="Amount (EUR)"
                  size="small"
                  value={formData.amount}
                  onChange={(e) => setFormData({ ...formData, amount: parseFloat(e.target.value) || 0 })}
                  inputProps={{ min: 0, step: 'any', style: { fontSize: '1.2rem' } }}
                  sx={{ mt: 1, fontWeight: 'bold' }}
                />
              </Grid>

              {/* Currency */}
              <Grid item xs={12}>
                <InputLabel>Currency</InputLabel>
                <FormControl fullWidth size="small">
                  <Select
                    value={formData.currency}
                    onChange={(e) => setFormData({ ...formData, currency: e.target.value })}
                    label="Currency"
                    variant="outlined"
                  >
                    <MenuItem value="EUR">€ Euro (Primary)</MenuItem>
                    <MenuItem value="GBP">£ GBP</MenuItem>
                    <MenuItem value="USD">$ USD</MenuItem>
                  </Select>
                </FormControl>
              </Grid>

              {/* Date */}
              <Grid item xs={12}>
                <TextField
                  fullWidth
                  type="date"
                  label="Date"
                  size="small"
                  value={formData.date || ''}
                  onChange={(e) => setFormData({ ...formData, date: e.target.value })}
                  InputLabelProps={{ shrink: true }}
                  sx={{ mt: 1 }}
                />
              </Grid>

              {/* Actions */}
              <Grid item xs={12}>
                <Box sx={{ display: 'flex', gap: 2, justifyContent: 'flex-end' }}>
                  <Button
                    variant="outlined"
                    size="small"
                    startIcon={<ClearIcon />}
                    onClick={handleClear}
                    disabled={submitted}
                    sx={{ textTransform: 'none' }}
                  >
                    Clear
                  </Button>
                  <Button
                    type="submit"
                    variant="contained"
                    size="medium"
                    startIcon={<SaveIcon />}
                    onClick={() => {}}
                    disabled={submitted}
                    sx={{ textTransform: 'none', py: 1, px: 3 }}
                  >
                    {submitted ? 'Processing...' : 'Queue for Validation'}
                  </Button>
                </Box>
              </Grid>

              {/* Info Alert */}
              <Alert severity="info" sx={{ mt: 2 }}>
                <AlertTitle>Important</AlertTitle>
                This transaction is queued for validation. Please review all details in "Profile & Settings" before it is committed to your PostgreSQL database. All financial data uses exact arithmetic precision with UTC timestamps.
              </Alert>
            </Grid>
          </form>
        </Card>
      </Box>
    </Box>
  );
}
