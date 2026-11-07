import React from 'react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { fireEvent, render, screen } from '@testing-library/react';
import { InlineEdit } from './InlineEdit';

const open = () => fireEvent.click(screen.getByRole('button', { name: 'Rename' }));
const input = () => screen.getByRole('textbox', { name: 'Rename' }) as HTMLInputElement;

describe('InlineEdit', () => {
  it('shows the value, or the placeholder when empty', () => {
    const { rerender } = render(<InlineEdit value="Early" onChange={vi.fn()} placeholder="Group 1" aria-label="Rename" />);
    expect(screen.getByText('Early')).toBeInTheDocument();
    rerender(<InlineEdit value="" onChange={vi.fn()} placeholder="Group 1" aria-label="Rename" />);
    expect(screen.getByText('Group 1')).toBeInTheDocument();
  });

  it('commits on Enter', () => {
    const onChange = vi.fn();
    render(<InlineEdit value="Early" onChange={onChange} aria-label="Rename" />);
    open();
    fireEvent.change(input(), { target: { value: 'Call family' } });
    fireEvent.keyDown(input(), { key: 'Enter' });
    expect(onChange).toHaveBeenCalledWith('Call family');
    expect(screen.queryByRole('textbox')).toBeNull();
  });

  it('commits on blur', () => {
    const onChange = vi.fn();
    render(<InlineEdit value="Early" onChange={onChange} aria-label="Rename" />);
    open();
    fireEvent.change(input(), { target: { value: 'Late' } });
    fireEvent.blur(input());
    expect(onChange).toHaveBeenCalledWith('Late');
  });

  it('cancels on Escape', () => {
    const onChange = vi.fn();
    render(<InlineEdit value="Early" onChange={onChange} aria-label="Rename" />);
    open();
    fireEvent.change(input(), { target: { value: 'Late' } });
    fireEvent.keyDown(input(), { key: 'Escape' });
    expect(onChange).not.toHaveBeenCalled();
    expect(screen.getByText('Early')).toBeInTheDocument();
  });

  it('does not call onChange when unchanged', () => {
    const onChange = vi.fn();
    render(<InlineEdit value="Early" onChange={onChange} aria-label="Rename" />);
    open();
    fireEvent.blur(input());
    expect(onChange).not.toHaveBeenCalled();
  });
});
