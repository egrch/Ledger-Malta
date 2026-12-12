import { createTheme, Theme } from '@mui/material/styles';
import CssBaseline from '@mui/material/CssBaseline';

const theme: Theme = createTheme({
  palette: {
    mode: 'light',
    primary: {
      main: '#1976d2',
    },
    secondary: {
      main: '#dc0045',
    },
  },
  typography: {
    fontFamily: [
      'Roboto',
      '-apple-system',
      'BlinkMacSystemFont',
      '.SFNSText-Regular',
      'San Francisco',
      'Helvetica',
      'Arial',
      'Segoe UI',
    ].join(','),
  },
});

export default theme;

/**
 * Create a React app with the configured theme.
 */
export function appWithTheme(props: { children: React.ReactNode }) {
  return props.children;
}

/**
 * Use the theme in a component.
 */
export const useTheme = () => theme;

