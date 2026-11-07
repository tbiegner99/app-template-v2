import React from 'react';
import { render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect } from 'vitest';
import { TitledText } from './TitledText';

describe('TitledText', () => {
  it('renders the label and the value', () => {
    render(<TitledText label="Expected back">2:00 PM</TitledText>);
    expect(screen.getByText('Expected back')).toBeInTheDocument();
    expect(screen.getByText('2:00 PM')).toBeInTheDocument();
  });

  it('defaults to default emphasis', () => {
    render(<TitledText label="A" data-id="t">B</TitledText>);
    expect(document.querySelector('[data-id="t"]')).toHaveAttribute('data-emphasis', 'default');
  });

  it('marks critical emphasis', () => {
    render(<TitledText label="A" emphasis="critical" data-id="t">B</TitledText>);
    expect(document.querySelector('[data-id="t"]')).toHaveAttribute('data-emphasis', 'critical');
  });
});
