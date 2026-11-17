'use client';

import React, { useEffect } from 'react';
import {
  Box,
  Typography,
  Paper,
  Grid,
  Card,
  CardContent,
  Button,
  MenuItem,
  FormControl,
  InputLabel,
  Select,
  TextField,
  Alert,
  AlertTitle,
  IconButton,
  Tooltip,
} from '@mui/material';
import { Refresh as RefreshIcon, Info } from '@mui/icons-material';
import useAppContext from '../hooks/useAppContext';
import type { Timestamp } from '../types/Timestamp';
import CurrencySelector from '../components/CurrencySelector';

export default function Profile() {
  const { isAuthenticated, refresh, setFinancialPeriod, setAccountingPeriod, setCurrency, currency, financialPeriod, accountingPeriod } = useAppContext();

  // Store UTC timestamp on first access
  useEffect(() => {
    const lastModified = new Date(new Date().toUTCString());
    localStorage.setItem('lm_lastModified', lastModified.toISOString());
  }, []);

  if (!isAuthenticated) {
    return (
      <Box
        sx={{
          display: 'flex',
          minHeight: '100vh',
          alignItems: 'center',
          justifyContent: 'center',
          flexDirection: 'column',
          bgcolor: '#f5f5f5',
        }}
      >
        <Typography variant="h4" gutterBottom>
          Ledger Malta - Private Access
        </Typography>
        <Typography variant="body1" color="textSecondary">
          Owner authentication required. Please contact your administrator to access this workspace.
        </Typography>
      </Box>
    );
  }

  return (
    <Box sx={{ bgcolor: '#f5f5f5', minHeight: '100vh' }}>
      <Box sx={{ maxWidth: 1200, margin: '0 auto', p: 4 }}>
        <Typography variant="h4" gutterBottom component="h1">
          Profile & Settings
        </Typography>
        
        <Paper sx={{ mt: 3, p: 3 }}>
          <Typography variant="body1" color="textSecondary" gutterBottom>
            Configure your private workspace settings below. All changes take effect immediately in your isolated accounting environment.
          </Typography>
        </Paper>

        {/* Currency Settings */}
        <Card sx={{ mb: 3 }}>
          <CardContent>
            <Typography variant="h6" component="h2" gutterBottom>
              Default Currency Configuration
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'center', mt: 2, flexWrap: 'wrap', gap: 2 }}>
              <TextField
                select
                size="small"
                label="Default Transaction Currency"
                value={currency}
                onChange={(e) => setCurrency(e.target.value)}
                sx={{ minWidth: 150, flexGrow: 1 }}
                SelectProps={{
                  native: false,
                  MenuProps: {
                    PaperProps: {
                      elevation: 3,
                      variant: 'outlined',
                    },
                  },
                }}
              >
                <MenuItem value="EUR" sx={{ fontSize: '0.9rem' }}>€ Euro (Primary) - Default for Malta</MenuItem>
                <MenuItem value="GBP" sx={{ fontSize: '0.9rem' }}>£ Pound Sterling</MenuItem>
                <MenuItem value="USD" sx={{ fontSize: '0.9rem' }}>$ US Dollar</MenuItem>
              </TextField>
              {currency === 'EUR' && (
                <Alert severity="success" sx={{ width: '100%', mt: 1 }}>
                  <IconButton aria-label="info-tooltip" size="small" component="span">
                    <Info />
                  </IconButton>
                  <AlertTitle>Primary Currency</AlertTitle>
                  EUR is the primary currency for Malta. All financial calculations use exact arithmetic with Euro as base unit.
                </Alert>
              )}
            </Box>
          </CardContent>
        </Card>

        {/* Financial Period */}
        <Card sx={{ mb: 3 }}>
          <CardContent>
            <Typography variant="h6" component="h2" gutterBottom>
              Financial Period Configuration
            </Typography>
            <Grid container spacing={2} sx={{ mt: 2 }}>
              <Grid item xs={12}>
                <TextField
                  size="small"
                  type="date"
                  label="Financial Year Start Date"
                  value={financialPeriod?.start ? new Date(financialPeriod.start).toISOString().split('T')[0] : ''}
                  onChange={(e) => setFinancialPeriod({ ...financialPeriod, start: e.target.value as Timestamp })}
                  InputLabelProps={{ shrink: true }}
                  sx={{ mt: 1 }}
                />
              </Grid>
              <Grid item xs={12}>
                <TextField
                  size="small"
                  type="date"
                  label="Financial Year End Date"
                  value={financialPeriod?.end ? new Date(financialPeriod.end).toISOString().split('T')[0] : ''}
                  onChange={(e) => setFinancialPeriod({ ...financialPeriod, end: e.target.value as Timestamp })}
                  InputLabelProps={{ shrink: true }}
                  sx={{ mt: 1 }}
                />
              </Grid>
            </Grid>
          </CardContent>
        </Card>

        {/* Accounting Period */}
        <Card sx={{ mb: 3 }}>
          <CardContent>
            <Typography variant="h6" component="h2" gutterBottom>
              Accounting Period Settings
            </Typography>
            <Grid container spacing={2} sx={{ mt: 2 }}>
              <Grid item xs={12}>
                <TextField
                  size="small"
                  label="Period Start Date"
                  value={accountingPeriod?.start ? new Date(accountingPeriod.start).toISOString().split('T')[0] : ''}
                  onChange={(e) => setAccountingPeriod({ ...accountingPeriod, start: e.target.value as Timestamp })}
                  InputLabelProps={{ shrink: true }}
                  sx={{ mt: 1 }}
                />
              </Grid>
              <Grid item xs={12}>
                <TextField
                  size="small"
                  label="Period End Date"
                  value={accountingPeriod?.end ? new Date(accountingPeriod.end).toISOString().split('T')[0] : ''}
                  onChange={(e) => setAccountingPeriod({ ...accountingPeriod, end: e.target.value as Timestamp })}
                  InputLabelProps={{ shrink: true }}
                  sx={{ mt: 1 }}
                />
              </Grid>
              <Grid item xs={12}>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                  <Typography variant="body2" color="textSecondary">
                    Period Length (Days):
                  </Typography>
                  <TextField
                    size="small"
                    type="number"
                    value={60}
                    onChange={(e) => {}}
                    sx={{ width: 80 }}
                  />
                </Box>
              </Grid>
            </Grid>
          </CardContent>
        </Card>

        {/* Refresh Button */}
        <Box sx={{ textAlign: 'center', mt: 3 }}>
          <Tooltip title="Refresh all application state">
            <Button
              variant="contained"
              size="large"
              startIcon={<RefreshIcon />}
              onClick={() => refresh()}
              sx={{
                bgcolor: '#1976d2',
                '&:hover': { bgcolor: '#1565c0' },
                textTransform: 'none',
                py: 1.2,
              }}
            >
              Refresh Workspace State
            </Button>
          </Tooltip>
        </Box>

        <Paper sx={{ mt: 3, p: 2 }}>
          <Typography variant="caption" color="textSecondary">
            All financial data is stored with UTC timestamps and processed with exact arithmetic precision. Changes are validated before committing to PostgreSQL.
          </Typography>
        </Paper>
      </Box>
    </Box>
  );
}
