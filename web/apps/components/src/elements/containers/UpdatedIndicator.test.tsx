import React from 'react';
import { render, screen, act } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { UpdatedIndicator } from './UpdatedIndicator';

describe('UpdatedIndicator', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  const setup = (extra: Partial<React.ComponentProps<typeof UpdatedIndicator>> = {}) => {
    let clock = 10_000;
    const now = () => clock;
    const utils = render(<UpdatedIndicator updatedAt={10_000} now={now} {...extra} />);
    const advance = (ms: number) =>
      act(() => {
        clock += ms;
        vi.advanceTimersByTime(ms);
      });
    return { ...utils, advance };
  };

  it('starts at "just now"', () => {
    setup();
    expect(screen.getByText('Updated just now')).toBeInTheDocument();
  });

  it('counts seconds, then minutes, then hours', () => {
    const { advance } = setup();
    advance(12_000);
    expect(screen.getByText('Updated 12s ago')).toBeInTheDocument();
    advance(3 * 60_000);
    expect(screen.getByText('Updated 3 min ago')).toBeInTheDocument();
    advance(60 * 60_000);
    expect(screen.getByText('Updated 1h ago')).toBeInTheDocument();
  });

  it('never reads the wall clock', () => {
    const dateNow = vi.spyOn(Date, 'now');
    const { advance } = setup();
    advance(5_000);
    expect(dateNow).not.toHaveBeenCalled();
  });

  it('shows the pulse dot only when live', () => {
    const { unmount } = setup({ live: true });
    expect(document.querySelector('[data-id="updated-indicator-dot"]')).toBeInTheDocument();
    unmount();
    setup({ live: false });
    expect(document.querySelector('[data-id="updated-indicator-dot"]')).not.toBeInTheDocument();
  });

  it('clears its interval on unmount', () => {
    const { unmount } = setup();
    expect(vi.getTimerCount()).toBe(1);
    unmount();
    expect(vi.getTimerCount()).toBe(0);
  });
});
