'use client';

import React, { useEffect } from 'react';
import type { AppProps } from 'next/app';
import { ThemeProvider, CssBaseline } from '@mui/material';
import { appWithTheme } from '../theme';

function MyApp({ Component, pageProps }: AppProps) {
  useEffect(() => {
    // Store timestamp in UTC when first accessed
    const lastModified = new Date(new Date().toUTCString());
    localStorage.setItem('lm_lastModified', lastModified.toISOString());
  }, []);

  return (
    <ThemeProvider {...appWithTheme}>
      <CssBaseline />
      <Component {...pageProps} />
    </ThemeProvider>
  );
}

export default appWithTheme(MyApp);
