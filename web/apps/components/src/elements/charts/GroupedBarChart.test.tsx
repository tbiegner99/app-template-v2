import React from 'react';
import { render, within } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { GroupedBarChart } from './GroupedBarChart';

let lastProps: Record<string, unknown> = {};
vi.mock('@mui/x-charts/BarChart', () => ({
  BarChart: (props: Record<string, unknown>) => {
    lastProps = props;
    return <div data-testid="mui-bar" />;
  },
}));

const series = [
  { id: 'executed', label: 'Completed', data: [2, 0, 1] },
  { id: 'normal', label: 'Pending', data: [30, 0, 7] },
];

describe('GroupedBarChart', () => {
  it('draws one bar per series within each group on a band axis', () => {
    render(<GroupedBarChart groups={['Aug', 'Sep', 'Oct']} series={series} groupAxisLabel="Month" />);
    expect(lastProps.xAxis).toEqual([{ scaleType: 'band', data: ['Aug', 'Sep', 'Oct'] }]);
    const drawn = lastProps.series as { id: string; label: string; data: number[] }[];
    expect(drawn.map((s) => s.label)).toEqual(['Completed', 'Pending']);
  });

  it('keeps empty groups as zero values instead of dropping them', () => {
    render(<GroupedBarChart groups={['Aug', 'Sep', 'Oct']} series={series} groupAxisLabel="Month" />);
    const drawn = lastProps.series as { data: number[] }[];
    expect(drawn[0].data).toEqual([2, 0, 1]);
    expect(drawn[0].data).toHaveLength(3);
  });

  it('starts the value axis at zero', () => {
    render(<GroupedBarChart groups={['Aug']} series={series} groupAxisLabel="Month" />);
    expect(lastProps.yAxis).toEqual([{ min: 0 }]);
  });

  it('lists exact counts per group in an accessible table', () => {
    render(<GroupedBarChart groups={['Aug', 'Sep', 'Oct']} series={series} groupAxisLabel="Month" data-id="b" />);
    const table = document.querySelector('[data-id="b-table"]') as HTMLElement;
    const rows = within(table).getAllByRole('row').map((r) => Array.from(r.querySelectorAll('th,td')).map((c) => c.textContent));
    expect(rows[0]).toEqual(['Month', 'Completed', 'Pending']);
    expect(rows[1]).toEqual(['Aug', '2', '30']);
    expect(rows[2]).toEqual(['Sep', '0', '0']);
  });
});
