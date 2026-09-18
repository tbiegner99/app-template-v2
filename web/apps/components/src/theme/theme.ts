import { createTheme, Theme } from '@mui/material';
import { tokens } from './Tokens';
import { Palette, SurfaceColors, SurfaceDarkColors } from './Palette';

export interface MiningTheme extends Theme {
  tokens: typeof tokens;
}

const typography = {
  h1: { fontSize: '2rem' },
  h2: { fontSize: '1.75rem' },
  h3: { fontSize: '1.5rem' },
  h4: { fontSize: '1.25rem' },
  h5: { fontSize: '1.125rem' },
  h6: { fontSize: '1rem' },
};

export const theme: MiningTheme = {
  ...createTheme({
    palette: {
      mode: 'light',
      primary: { main: tokens.Colors.primary },
      secondary: { main: tokens.Colors.secondary },
      background: {
        default: SurfaceColors.surface,
        paper: SurfaceColors.surfaceVariant,
      },
      error: { main: tokens.Colors.error },
    },
    typography,
  }),
  tokens,
};

export const darkTheme: MiningTheme = {
  ...createTheme({
    palette: {
      mode: 'dark',
      primary: { main: Palette.navy[900] }, // nav uses navy[900], darker than surface
      secondary: { main: tokens.Colors.secondary },
      background: {
        default: SurfaceDarkColors.surface,  // navy[800]
        paper: SurfaceDarkColors.surfaceVariant, // navy[700]
      },
      error: { main: tokens.Colors.error },
    },
    typography,
  }),
  tokens,
};
