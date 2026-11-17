'use client';

import React, { useEffect } from 'react';
import { Box, Typography } from '@mui/material';
import DashboardLayout from '../components/layout/DashboardLayout';
import useAppContext from '../hooks/useAppContext';
import type { Timestamp } from '../types/Timestamp';

export default function Home() {
  const { isAuthenticated, refresh } = useAppContext();
  
  // Ensure UTC timestamp is stored on first access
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
    <DashboardLayout refresh={refresh}>
      <Typography variant="h5" align="center" sx={{ pb: 3 }}>
        Welcome, Owner
      </Typography>
      <Typography variant="body2" align="center" color="textSecondary">
        Your private sole-trader workspace. All financial data is stored securely in PostgreSQL with UTC timestamp processing and browser-local presentation.
      </Typography>
    </DashboardLayout>
  );
}
