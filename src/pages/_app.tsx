'use client';

import React, { useEffect } from 'react';
import type { AppProps } from 'next/app';
import { ThemeProvider, CssBaseline } from '@mui/material';
import { AppProvider } from '../app/context/AppContext';
import theme from '../theme';

function MyApp({ Component, pageProps }: AppProps) {
  useEffect(() => {
    // Client-only: Store timestamp in UTC when first accessed
    if (typeof window === 'undefined') return;
    const lastModified = new Date(new Date().toUTCString());
    localStorage.setItem('lm_lastModified', lastModified.toISOString());
  }, []);

  return (
    <ThemeProvider theme={theme}>
      <CssBaseline />
      <AppProvider>
        <Component {...pageProps} />
      </AppProvider>
    </ThemeProvider>
  );
}

export default MyApp;
