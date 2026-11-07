import React from 'react';
import { render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect } from 'vitest';
import { StatusBanner } from './StatusBanner';

describe('StatusBanner', () => {
  it('renders label, headline and subtext', () => {
    render(
      <StatusBanner tone="alert" label="Alert" headline="Alex hasn't checked in" subtext="47 min overdue" />
    );
    expect(screen.getByText('Alert')).toBeInTheDocument();
    expect(screen.getByText("Alex hasn't checked in")).toBeInTheDocument();
    expect(screen.getByText('47 min overdue')).toBeInTheDocument();
  });

  it('announces changes politely', () => {
    render(<StatusBanner tone="active" label="Active" headline="Alex is out" />);
    const banner = screen.getByRole('status');
    expect(banner).toHaveAttribute('aria-live', 'polite');
  });

  it.each(['alert', 'active', 'success'] as const)('exposes the %s tone', (tone) => {
    render(<StatusBanner tone={tone} label="L" headline="H" data-id="b" />);
    expect(document.querySelector('[data-id="b"]')).toHaveAttribute('data-tone', tone);
  });

  it('omits subtext when not given', () => {
    render(<StatusBanner tone="success" label="Safe" headline="Alex is safe" />);
    expect(screen.queryByText('47 min overdue')).not.toBeInTheDocument();
  });
});
