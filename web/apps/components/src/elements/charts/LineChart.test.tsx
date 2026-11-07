import React from 'react';
import { render, screen, within } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { LineChart } from './LineChart';

let lastProps: Record<string, unknown> = {};
vi.mock('@mui/x-charts/LineChart', () => ({
  LineChart: (props: Record<string, unknown>) => {
    lastProps = props;
    return <div data-testid="mui-line" />;
  },
}));

const series = [
  { id: 'free', label: 'Free', data: [4, 5, null] },
  { id: 'plus', label: 'Plus', data: [1, null, 2] },
];

describe('LineChart', () => {
  it('draws one line per series on a point axis of the given labels', () => {
    render(<LineChart xLabels={['d1', 'd2', 'd3']} series={series} xAxisLabel="Date" />);
    const drawn = lastProps.series as { id: string }[];
    expect(drawn.map((s) => s.id)).toEqual(['free', 'plus']);
    expect(lastProps.xAxis).toEqual([{ scaleType: 'point', data: ['d1', 'd2', 'd3'] }]);
  });

  it('passes missing values through as gaps, never as zero', () => {
    render(<LineChart xLabels={['d1', 'd2', 'd3']} series={series} xAxisLabel="Date" />);
    const drawn = lastProps.series as { data: (number | null)[]; connectNulls: boolean }[];
    expect(drawn[0].data).toEqual([4, 5, null]);
    expect(drawn[0].connectNulls).toBe(false);
  });

  it('gives each line its own color', () => {
    render(<LineChart xLabels={['d1']} series={series} xAxisLabel="Date" />);
    const colors = lastProps.colors as string[];
    expect(new Set(colors).size).toBe(2);
  });

  it('exposes every value in an accessible table, with gaps left blank', () => {
    render(<LineChart xLabels={['d1', 'd2', 'd3']} series={series} xAxisLabel="Date" data-id="l" />);
    const table = document.querySelector('[data-id="l-table"]') as HTMLElement;
    expect(within(table).getByRole('columnheader', { name: 'Date' })).toBeInTheDocument();
    expect(within(table).getByRole('columnheader', { name: 'Plus' })).toBeInTheDocument();
    const cells = within(table).getAllByRole('row').map((r) => Array.from(r.querySelectorAll('th,td')).map((c) => c.textContent));
    expect(cells[1]).toEqual(['d1', '4', '1']);
    expect(cells[2]).toEqual(['d2', '5', '']);
    expect(screen.getByTestId('mui-line')).toBeInTheDocument();
  });
});
