'use client';

import React, { useEffect } from 'react';
import { Box, Typography, Paper, Grid, Card, CardContent } from '@mui/material';
import useAppContext from '../hooks/useAppContext';
import DashboardLayout from '../components/layout/DashboardLayout';
import type { Timestamp } from '../types/Timestamp';

export default function Dashboard() {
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
          Owner authentication required. Please contact your administrator to access this workspace.
        </Typography>
      </Box>
    );
  }

  return (
    <DashboardLayout refresh={refresh}>
      <Box sx={{ p: 4 }}>
        <Typography variant="h4" gutterBottom>
          Dashboard
        </Typography>
        
        <Grid container spacing={3} sx={{ mt: 2 }}>
          {/* Welcome Card */}
          <Card sx={{ minWidth: 300 }}>
            <CardContent>
              <Typography variant="h6" component="h4">
                Welcome to Your Private Workspace
              </Typography>
              <Typography variant="body2" color="textSecondary" sx={{ mt: 1 }}>
                This is your secure sole-trader accounting environment. All financial data is processed with exact arithmetic precision and stored in PostgreSQL.
              </Typography>
            </CardContent>
          </Card>

          {/* Quick Stats Placeholder */}
          <Grid item xs={12} md={4}>
            <Paper sx={{ p: 2, height: '100%' }}>
              <Typography variant="body1" color="textSecondary">
                Total Transactions
              </Typography>
              <Typography variant="h5">
                0
              </Typography>
              <Typography variant="caption" color="textSecondary" sx={{ mt: 1 }}>
                Record via ledger accounts or direct entry
              </Typography>
            </Paper>
          </Grid>

          <Grid item xs={12} md={4}>
            <Paper sx={{ p: 2, height: '100%' }}>
              <Typography variant="body1" color="textSecondary">
                Tax Return Status
              </Typography>
              <Typography variant="h5" color="success.main">
                Not Filed
              </Typography>
              <Typography variant="caption" color="textSecondary" sx={{ mt: 1 }}>
                File via Forms & Documents when ready
              </Typography>
            </Paper>
          </Grid>

          <Grid item xs={12} md={4}>
            <Paper sx={{ p: 2, height: '100%' }}>
              <Typography variant="body1" color="textSecondary">
                Last Financial Period
              </Typography>
              <Typography variant="h5">
                Pending Configuration
              </Typography>
              <Typography variant="caption" color="textSecondary" sx={{ mt: 1 }}>
                Set up date-only accounting periods in Profile
              </Typography>
            </Paper>
          </Grid>

          {/* Quick Actions */}
          <Paper sx={{ p: 3, mt: 2 }}>
            <Typography variant="h6">Quick Actions</Typography>
            <Box sx={{ display: 'flex', gap: 1, mt: 2 }}>
              <a href="/forms" style={{ textDecoration: 'none', color: 'primary.main' }}>
                View Forms & Documents
              </a>
              <span>&bull;</span>
              <a href="/ledger-accounts" style={{ textDecoration: 'none', color: 'secondary.main' }}>
                Ledger Accounts
              </a>
              <span>&bull;</span>
              <a href="/balance-sheet" style={{ textDecoration: 'none', color: 'success.main' }}>
                Balance Sheet
              </a>
              <span>&bull;</span>
              <a href="/profit-and-loss" style={{ textDecoration: 'none', color: 'warning.main' }}>
                Profit & Loss
              </a>
            </Box>
          </Paper>
        </Grid>
      </Box>
    </DashboardLayout>
  );
}
