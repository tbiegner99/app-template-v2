import React from 'react';
import { render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect } from 'vitest';
import { Timeline } from './Timeline';

const items = [
  { id: 'b', time: '2:05 PM', title: 'Alert sent', tone: 'alert' as const },
  { id: 'a', time: '12:30 PM', title: 'Started', detail: 'Hike' },
];

describe('Timeline', () => {
  it('renders nothing for no items', () => {
    const { container } = render(<Timeline items={[]} />);
    expect(container).toBeEmptyDOMElement();
  });

  it('is an ordered list in the order given', () => {
    render(<Timeline items={items} />);
    const list = screen.getByRole('list');
    expect(list.tagName).toBe('OL');
    const rows = screen.getAllByRole('listitem');
    expect(rows[0]).toHaveTextContent('Alert sent');
    expect(rows[1]).toHaveTextContent('Started');
  });

  it('shows time, title and optional detail', () => {
    render(<Timeline items={items} />);
    expect(screen.getByText('12:30 PM')).toBeInTheDocument();
    expect(screen.getByText('Hike')).toBeInTheDocument();
  });

  it('marks alert items', () => {
    render(<Timeline items={items} data-id="tl" />);
    expect(document.querySelector('[data-id="tl-item-b"]')).toHaveAttribute('data-tone', 'alert');
    expect(document.querySelector('[data-id="tl-item-a"]')).toHaveAttribute('data-tone', 'default');
  });
});
