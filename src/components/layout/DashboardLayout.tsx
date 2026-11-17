// Ledger Malta - Dashboard Layout Component
// Provides navigation, main content area, and layout structure
// SSR compatible with Material UI v9

'use client';

import React from 'react';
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
  useTheme,
} from '@mui/material';
import { Outlet } from 'react-router-dom';

import AccountBalanceRounded from '@mui/icons-material/AccountBalance';
import HomeOutlined from '@mui/icons-material/HomeOutlined';
import PersonOutline from '@mui/icons-material/PersonOutline';
import MenuOutlined from '@mui/icons-material/MenuOutlined';
import LogoutOutlined from '@mui/icons-material/LogoutOutlined';

/**
 * DashboardLayout - Main layout wrapper for Ledger Malta application.
 * Provides navigation, drawer menu, and responsive design.
 */
export default function DashboardLayout() {
  const theme = useTheme();
  const [opened, setOpened] = React.useState(true);

  const navigationItems = [
    { icon: <HomeOutlined />, text: 'Dashboard', path: '/' },
    { icon: <AccountBalanceRounded />, text: 'Accounts', path: '/accounts' },
    { icon: <PersonOutline />, text: 'Profile', path: '/profile' },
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
            <MenuOutlined />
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
              <LogoutOutlined />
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
