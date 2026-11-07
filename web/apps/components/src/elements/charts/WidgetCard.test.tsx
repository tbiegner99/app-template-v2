import React from 'react';
import { render, screen, fireEvent } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { WidgetCard, WidgetCardProps } from './WidgetCard';

const base: WidgetCardProps = {
  title: 'Devices',
  status: 'ready',
  loadingLabel: 'Loading…',
  emptyLabel: 'No data yet',
  errorLabel: 'Could not load',
  retryLabel: 'Retry',
};

describe('WidgetCard', () => {
  it('shows children and actions when ready', () => {
    render(
      <WidgetCard {...base} actions={<button>Toggle</button>}>
        <p>chart</p>
      </WidgetCard>,
    );
    expect(screen.getByText('chart')).toBeInTheDocument();
    expect(screen.getByText('Toggle')).toBeInTheDocument();
    expect(screen.getByRole('heading', { name: 'Devices' })).toBeInTheDocument();
  });

  it('keeps the actions in the empty and error states so the view can be switched', () => {
    const { rerender } = render(<WidgetCard {...base} status="error" actions={<button>Toggle</button>} />);
    expect(screen.getByText('Toggle')).toBeInTheDocument();
    rerender(<WidgetCard {...base} status="empty" actions={<button>Toggle</button>} />);
    expect(screen.getByText('Toggle')).toBeInTheDocument();
  });

  it('shows a loading status and hides children and actions', () => {
    render(
      <WidgetCard {...base} status="loading" actions={<button>Toggle</button>}>
        <p>chart</p>
      </WidgetCard>,
    );
    expect(screen.getByRole('status')).toHaveTextContent('Loading…');
    expect(screen.queryByText('chart')).not.toBeInTheDocument();
    expect(screen.queryByText('Toggle')).not.toBeInTheDocument();
  });

  it('shows the empty message', () => {
    render(<WidgetCard {...base} status="empty" />);
    expect(screen.getByText('No data yet')).toBeInTheDocument();
  });

  it('shows an error alert with a working retry', () => {
    const onRetry = vi.fn();
    render(<WidgetCard {...base} status="error" onRetry={onRetry} />);
    expect(screen.getByRole('alert')).toHaveTextContent('Could not load');
    fireEvent.click(screen.getByRole('button', { name: 'Retry' }));
    expect(onRetry).toHaveBeenCalledTimes(1);
  });

  it('omits the retry button when there is nothing to retry', () => {
    render(<WidgetCard {...base} status="error" />);
    expect(screen.queryByRole('button', { name: 'Retry' })).not.toBeInTheDocument();
  });

  it('exposes its status for tests', () => {
    render(<WidgetCard {...base} status="empty" data-id="w" />);
    expect(document.querySelector('[data-id="w"]')).toHaveAttribute('data-status', 'empty');
  });
});
