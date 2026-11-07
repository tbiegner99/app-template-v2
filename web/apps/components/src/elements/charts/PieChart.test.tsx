import React from 'react';
import { render, screen, fireEvent } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { PieChart } from './PieChart';

// The real chart measures its container and draws SVG, neither of which jsdom does. Stub it with
// one clickable element per arc that fires onItemClick the way the library does.
vi.mock('@mui/x-charts/PieChart', () => ({
  PieChart: (props: {
    series: { data: { id: string; label: string; value: number }[] }[];
    onItemClick?: (e: unknown, id: { dataIndex: number }) => void;
  }) => (
    <div data-testid="mui-pie">
      {props.series[0].data.map((d, i) => (
        <div key={d.id} data-testid={`arc-${d.id}`} onClick={(e) => props.onItemClick?.(e, { dataIndex: i })} />
      ))}
    </div>
  ),
}));

const slices = [
  { id: 'ios', label: 'iOS', value: 6 },
  { id: 'android', label: 'Android', value: 2 },
];

describe('PieChart', () => {
  it('shows each slice with its exact count and percentage as text', () => {
    render(<PieChart slices={slices} otherLabel="Other" />);
    expect(screen.getByText('6 (75%)')).toBeInTheDocument();
    expect(screen.getByText('2 (25%)')).toBeInTheDocument();
  });

  it('reports 0% rather than NaN when everything is zero', () => {
    render(<PieChart slices={[{ id: 'a', label: 'A', value: 0 }]} otherLabel="Other" />);
    expect(screen.getByText('0 (0%)')).toBeInTheDocument();
  });

  it('drills in from a legend row', () => {
    const onSliceClick = vi.fn();
    render(<PieChart slices={slices} otherLabel="Other" onSliceClick={onSliceClick} />);
    fireEvent.click(screen.getByRole('button', { name: /iOS/ }));
    expect(onSliceClick).toHaveBeenCalledWith('ios');
  });

  it('drills in from an arc click', () => {
    const onSliceClick = vi.fn();
    render(<PieChart slices={slices} otherLabel="Other" onSliceClick={onSliceClick} />);
    fireEvent.click(screen.getByTestId('arc-android'));
    expect(onSliceClick).toHaveBeenCalledWith('android');
  });

  it('renders plain rows, not buttons, when drilling is off', () => {
    render(<PieChart slices={slices} otherLabel="Other" />);
    expect(screen.queryByRole('button', { name: /iOS/ })).not.toBeInTheDocument();
  });

  it('shows a back control with a caption only when given onBack', () => {
    const onBack = vi.fn();
    const { rerender } = render(<PieChart slices={slices} otherLabel="Other" />);
    expect(screen.queryByText('Back')).not.toBeInTheDocument();

    rerender(<PieChart slices={slices} otherLabel="Other" onBack={onBack} backLabel="Back" caption="iOS versions" />);
    fireEvent.click(screen.getByText('Back'));
    expect(onBack).toHaveBeenCalledTimes(1);
    expect(screen.getByText('iOS versions')).toBeInTheDocument();
  });

  it('folds slices beyond the maximum into a non-drillable Other', () => {
    const many = Array.from({ length: 5 }, (_, i) => ({ id: `v${i}`, label: `V${i}`, value: 10 - i }));
    const onSliceClick = vi.fn();
    render(<PieChart slices={many} otherLabel="Other" maxSlices={3} onSliceClick={onSliceClick} />);
    expect(screen.getByText('Other')).toBeInTheDocument();
    // maxSlices 3 keeps the two largest (10, 9); the rest (8 + 7 + 6) fold into Other.
    expect(screen.getByText(/^21 \(/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /Other/ })).not.toBeInTheDocument();
    fireEvent.click(screen.getByTestId('arc-__other__'));
    expect(onSliceClick).not.toHaveBeenCalled();
  });
});
