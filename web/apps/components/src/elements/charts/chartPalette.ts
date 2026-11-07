import { Theme } from '@mui/material/styles';

/**
 * Categorical series colors, taken from the theme's palette roles so a retheme recolors every chart
 * (Constitution VI, XXIII). Cycles when a chart has more series than colors.
 */
export function chartPalette(theme: Theme): string[] {
  const p = theme.palette;
  return [
    p.primary.main,
    p.secondary.main,
    p.success.main,
    p.warning.main,
    p.info.main,
    p.error.main,
    p.primary.dark,
    p.secondary.dark,
  ];
}

/** The n-th palette color, wrapping around. */
export function paletteColor(palette: string[], index: number): string {
  return palette[index % palette.length];
}

export interface ChartSlice {
  id: string;
  label: string;
  value: number;
}

export const OTHER_SLICE_ID = '__other__';

/**
 * Keeps the largest `max - 1` slices and folds the rest into one "Other" slice, so a pie never has
 * more slices than the eye can tell apart. Returns the input untouched when it already fits.
 */
export function groupSmallSlices(slices: ChartSlice[], max: number, otherLabel: string): ChartSlice[] {
  if (slices.length <= max) {
    return slices;
  }
  const sorted = [...slices].sort((a, b) => b.value - a.value);
  const kept = sorted.slice(0, max - 1);
  const rest = sorted.slice(max - 1).reduce((sum, s) => sum + s.value, 0);
  return [...kept, { id: OTHER_SLICE_ID, label: otherLabel, value: rest }];
}
