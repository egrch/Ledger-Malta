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

export default function Profile() {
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
