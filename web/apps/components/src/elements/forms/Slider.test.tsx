import React from 'react';
import { render, screen, fireEvent } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { Slider } from './Slider';

describe('Slider', () => {
  it('is named and shows its value to assistive technology', () => {
    render(<Slider value={250} onChange={vi.fn()} min={100} max={5000} label="Radius" valueText={(v) => `${v} m`} />);
    const slider = screen.getByRole('slider', { name: 'Radius' });
    expect(slider).toHaveAttribute('aria-valuenow', '250');
    expect(slider).toHaveAttribute('aria-valuemin', '100');
    expect(slider).toHaveAttribute('aria-valuemax', '5000');
    expect(slider).toHaveAttribute('aria-valuetext', '250 m');
  });

  it('reports the new value when moved with the keyboard', () => {
    const onChange = vi.fn();
    render(<Slider value={250} onChange={onChange} min={100} max={5000} step={50} label="Radius" />);
    fireEvent.keyDown(screen.getByRole('slider'), { key: 'ArrowRight' });
    expect(onChange).toHaveBeenCalledWith(300);
  });

  it('keeps the thumb inside the range when the value is outside it', () => {
    render(<Slider value={99999} onChange={vi.fn()} min={100} max={5000} label="Radius" />);
    expect(screen.getByRole('slider')).toHaveAttribute('aria-valuenow', '5000');
  });

  it('can be disabled', () => {
    render(<Slider value={250} onChange={vi.fn()} min={100} max={5000} label="Radius" disabled />);
    expect(screen.getByRole('slider')).toBeDisabled();
  });
});
