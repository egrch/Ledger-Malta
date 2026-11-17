'use client';

import React, { useEffect } from 'react';
import { Box, Typography, Paper } from '@mui/material';
import useAppContext from '../hooks/useAppContext';
import DashboardLayout from '../components/layout/DashboardLayout';
import type { Timestamp } from '../types/Timestamp';

export default function BalanceSheet() {
  const { isAuthenticated, refresh } = useAppContext();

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
          Owner authentication required.
        </Typography>
      </Box>
    );
  }

  return (
    <DashboardLayout refresh={refresh}>
      <Box sx={{ p: 4 }}>
        <Typography variant="h4" gutterBottom>
          Balance Sheet
        </Typography>
        <Paper sx={{ p: 3, mb: 2 }}>
          <Typography variant="body1" color="textSecondary">
            Your balance sheet data is being calculated from your ledger accounts.
          </Typography>
        </Paper>
      </Box>
    </DashboardLayout>
  );
}
