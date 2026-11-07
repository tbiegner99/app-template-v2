import React from 'react';
import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { AnnouncementBanner, AnnouncementList } from './AnnouncementBanner';

describe('AnnouncementBanner', () => {
  it.each([
    ['ERROR', 'MuiAlert-colorError'],
    ['WARNING', 'MuiAlert-colorWarning'],
    ['INFO', 'MuiAlert-colorInfo'],
    ['SUCCESS', 'MuiAlert-colorSuccess'],
  ] as const)('styles %s with the theme color for that severity', (severity, cls) => {
    const { container } = render(<AnnouncementBanner severity={severity} title="T" message="M" />);
    expect(container.querySelector(`.${cls}`)).not.toBeNull();
    expect(container.querySelector(`[data-severity="${severity}"]`)).not.toBeNull();
  });

  it('shows the title and message', () => {
    render(<AnnouncementBanner severity="INFO" title="Maintenance" message={'Tonight\nat 9'} />);
    expect(screen.getByText('Maintenance')).toBeTruthy();
    expect(screen.getByText(/Tonight/)).toBeTruthy();
  });

  it('renders markup as literal text, never as HTML', () => {
    const { container } = render(
      <AnnouncementBanner severity="WARNING" title="<b>Bold</b>" message={'<img src=x onerror=alert(1)><script>alert(1)</script>'} />,
    );
    expect(container.querySelector('script')).toBeNull();
    expect(container.querySelector('img')).toBeNull();
    expect(container.querySelector('b')).toBeNull();
    expect(screen.getByText('<b>Bold</b>')).toBeTruthy();
  });

  it('announces errors assertively and others politely', () => {
    const { rerender } = render(<AnnouncementBanner severity="ERROR" title="T" message="M" />);
    expect(screen.getByRole('alert')).toBeTruthy();
    rerender(<AnnouncementBanner severity="INFO" title="T" message="M" />);
    expect(screen.getByRole('status')).toBeTruthy();
  });
});

describe('AnnouncementList', () => {
  it('renders nothing when there are no announcements', () => {
    const { container } = render(<AnnouncementList announcements={[]} />);
    expect(container.firstChild).toBeNull();
  });

  it('renders one banner per announcement in the given order', () => {
    render(
      <AnnouncementList
        announcements={[
          { id: 'a', severity: 'ERROR', title: 'First', message: 'm1' },
          { id: 'b', severity: 'INFO', title: 'Second', message: 'm2' },
        ]}
      />,
    );
    const titles = screen.getAllByText(/First|Second/).map((n) => n.textContent);
    expect(titles).toEqual(['First', 'Second']);
  });
});
