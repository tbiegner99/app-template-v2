import React from 'react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { fireEvent, render, screen } from '@testing-library/react';
import { SegmentedButton } from './SegmentedButton';

const items = [
  { key: 'a', label: 'Alpha' },
  { key: 'b', label: 'Beta' },
];

describe('SegmentedButton', () => {
  it('marks the selected segment as pressed', () => {
    render(<SegmentedButton value="b" items={items} />);
    expect(screen.getByRole('button', { name: 'Beta' })).toHaveAttribute('aria-pressed', 'true');
    expect(screen.getByRole('button', { name: 'Alpha' })).toHaveAttribute('aria-pressed', 'false');
  });

  it('reports the clicked segment', () => {
    const onChange = vi.fn();
    render(<SegmentedButton value="a" items={items} onChange={onChange} />);
    fireEvent.click(screen.getByRole('button', { name: 'Beta' }));
    expect(onChange).toHaveBeenCalledWith('b');
  });

  it('ignores a click on the selected segment', () => {
    const onChange = vi.fn();
    render(<SegmentedButton value="a" items={items} onChange={onChange} />);
    fireEvent.click(screen.getByRole('button', { name: 'Alpha' }));
    expect(onChange).not.toHaveBeenCalled();
  });
});
