// Ledger Malta - Dashboard Layout Component
// Provides navigation, main content area, and layout structure
// SSR compatible with Material UI v9

'use client';

import React, { useState } from 'react';
import { useTheme } from '@mui/material/styles';
import {
  Drawer,
  Box,
  AppBar,
  Toolbar,
  Typography,
  List,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Avatar,
  IconButton,
} from '@mui/material';
import { Outlet } from 'react-router-dom';

// Props for DashboardLayout to accept optional props from parent
interface DashboardLayoutProps {
  refresh?: boolean;
  children?: React.ReactNode;
}

/**
 * DashboardLayout - Main layout wrapper for Ledger Malta application.
 * Provides navigation, drawer menu, and responsive design.
 */
export default function DashboardLayout(props: DashboardLayoutProps) {
  const theme = useTheme();
  const { refresh } = props; // Accept optional props from parent for refresh capability
  
  const [opened, setOpened] = React.useState(true);

  // Refresh mechanism triggered by parent component when needed
  if (refresh) {
    // Refresh data via API call here as needed
    console.log('DashboardLayout refresh requested');
  }

  const navigationItems = [
    { icon: (
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <rect x="3" y="3" width="7" height="9" rx="1" />
        <rect x="14" y="3" width="7" height="5" rx="1" />
        <rect x="14" y="12" width="7" height="9" rx="1" />
        <rect x="3" y="16" width="7" height="5" rx="1" />
      </svg>
    ), text: 'Dashboard', path: '/' },
    { icon: (
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <path d="M12 7V3M12 7l6.5-3M12 7l-6.5-3" />
        <line x1="9" y1="21" x2="9.01" y2="21" />
        <line x1="15" y1="21" x2="15" y2="21" />
        <line x1="18" y1="15" x2="18" y2="15" />
        <line x1="14.7" y1="10.3" x2="14.7" y2="10.3" />
      </svg>
    ), text: 'Accounts', path: '/accounts' },
  ];

  return (
    <Box sx={{ display: 'flex', height: '100vh' }}>
      {/* App Bar */}
      <AppBar position="fixed" elevation={1}>
        <Toolbar>
          <IconButton
            color="inherit"
            aria-label="menu for visual impairment users"
            onClick={() => setOpened(!opened)}
          >
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <line x1="3" y1="12" x2="21" y2="12" />
              <line x1="3" y1="6" x2="21" y2="6" />
              <line x1="3" y1="18" x2="21" y2="18" />
            </svg>
          </IconButton>

          <Typography variant="h6" noWrap sx={{ mr: 2 }}>
            Ledger Malta
          </Typography>

          <Box sx={{ flex: 1, display: 'flex', justifyContent: 'flex-end' }}>
            <IconButton color="inherit">
              <Avatar
                src={`data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI+PGNpcmNsZSBjeD0iMiIgeT0iMTYiIHI9IjEiIGZpbGw9ImJsYWNrIi8+PC9zdmc+`}
                sx={{ width: 32, height: 32 }}
              />
            </IconButton>
            <IconButton color="inherit">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                <polyline points="16 17 22 12 16 7" />
                <line x1="21" y1="9" x2="9" y2="9" />
              </svg>
            </IconButton>
          </Box>
        </Toolbar>
      </AppBar>

      {/* Drawer Navigation */}
      <Drawer
        variant={opened ? "permanent" : "temporary"}
        open={opened}
        sx={{
          width: 240,
          flexShrink: 0,
          '& .MuiDrawer-paper': { width: 240, flexShrink: 0 },
          backgroundColor: theme.palette.primary.main,
        }}
      >
        <Toolbar sx={{ px: 1.5 }}>
          <Typography variant="h6" noWrap>
            Ledger Malta
          </Typography>
        </Toolbar>

        <List>
          {navigationItems.map((item) => (
            <ListItemButton key={item.path} component="a" href={item.path}>
              <ListItemIcon sx={{ color: 'white' }}>{item.icon}</ListItemIcon>
              <ListItemText primary={item.text} />
            </ListItemButton>
          ))}
        </List>

        <Box sx={{ mt: 2, p: 1 }}>
          <Typography variant="caption" display="block" sx={{ color: 'white' }}>
            {new Date().getFullYear()} Ledger Malta. All rights reserved.
          </Typography>
        </Box>
      </Drawer>

      {/* Main Content Area */}
      <Box
        component="main"
        sx={{
          ml: { xs: opened ? 240 : 0, md: 260 },
          pt: 16,
          px: { xs: 2, md: 4 },
        }}
      >
        <Box
          sx={{
            p: 3,
            borderRadius: 2,
            backgroundColor: theme.palette.background.default,
            boxShadow: theme.shadows[1],
          }}
        >
          {/* Render all routes using Outlet */}
          <Outlet />
        </Box>
      </Box>
    </Box>
  );
}
