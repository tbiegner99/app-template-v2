import { describe, it, expect } from 'vitest';
import { createTheme } from '@mui/material/styles';
import { chartPalette, paletteColor, groupSmallSlices, OTHER_SLICE_ID } from './chartPalette';

describe('chartPalette', () => {
  it('takes its colors from the theme palette roles', () => {
    const theme = createTheme({ palette: { primary: { main: '#111111' }, secondary: { main: '#222222' } } });
    const palette = chartPalette(theme);
    expect(palette[0]).toBe('#111111');
    expect(palette[1]).toBe('#222222');
    expect(palette).toHaveLength(8);
  });

  it('wraps around when there are more series than colors', () => {
    const palette = ['a', 'b', 'c'];
    expect(paletteColor(palette, 0)).toBe('a');
    expect(paletteColor(palette, 4)).toBe('b');
  });
});

describe('groupSmallSlices', () => {
  const slices = [
    { id: 'a', label: 'A', value: 5 },
    { id: 'b', label: 'B', value: 9 },
    { id: 'c', label: 'C', value: 1 },
    { id: 'd', label: 'D', value: 2 },
  ];

  it('returns the slices as they are when they fit', () => {
    expect(groupSmallSlices(slices, 4, 'Other')).toBe(slices);
  });

  it('folds everything beyond max - 1 into one Other slice, largest kept first', () => {
    const grouped = groupSmallSlices(slices, 3, 'Other');
    expect(grouped.map((s) => s.id)).toEqual(['b', 'a', OTHER_SLICE_ID]);
    expect(grouped[2]).toEqual({ id: OTHER_SLICE_ID, label: 'Other', value: 3 });
  });

  it('keeps the total unchanged', () => {
    const total = (xs: { value: number }[]) => xs.reduce((s, x) => s + x.value, 0);
    expect(total(groupSmallSlices(slices, 2, 'Other'))).toBe(total(slices));
  });
});
