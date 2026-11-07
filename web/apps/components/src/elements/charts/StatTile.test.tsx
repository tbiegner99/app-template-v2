import React from 'react';
import { render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect } from 'vitest';
import { StatTile } from './StatTile';

const change = (current: number, previous: number, goodDirection?: 'up' | 'down') => ({
  current,
  previous,
  goodDirection,
  comparedTo: 'vs previous 6 months',
});

describe('StatTile', () => {
  it('shows the label and value', () => {
    render(<StatTile label="Total users" value="5,210" />);
    expect(screen.getByText('Total users')).toBeInTheDocument();
    expect(screen.getByText('5,210')).toBeInTheDocument();
  });

  it('omits the change row when there is no prior period', () => {
    render(<StatTile label="Active items" value="3" data-id="t" />);
    expect(document.querySelector('[data-id="t-change"]')).not.toBeInTheDocument();
  });

  it('shows a rise as +delta with the comparison text', () => {
    render(<StatTile label="New users" value="410" change={change(410, 365)} data-id="t" />);
    expect(screen.getByText('+45 vs previous 6 months')).toBeInTheDocument();
    expect(document.querySelector('[data-id="t-change"]')).toHaveAttribute('data-direction', 'up');
  });

  it('shows a fall as a negative delta', () => {
    render(<StatTile label="Failures" value="8" change={change(8, 11, 'down')} data-id="t" />);
    expect(screen.getByText('-3 vs previous 6 months')).toBeInTheDocument();
    expect(document.querySelector('[data-id="t-change"]')).toHaveAttribute('data-direction', 'down');
  });

  it('rounds the change so decimal values show no float noise', () => {
    render(<StatTile label="Rate" value="3.6%" change={change(3.6, 4.1, 'down')} data-id="t" />);
    expect(screen.getByText('-0.5 vs previous 6 months')).toBeInTheDocument();
  });

  it('shows no change as flat', () => {
    render(<StatTile label="Issues" value="7" change={change(7, 7)} data-id="t" />);
    expect(screen.getByText('0 vs previous 6 months')).toBeInTheDocument();
    expect(document.querySelector('[data-id="t-change"]')).toHaveAttribute('data-direction', 'flat');
  });
});
