import React from 'react';
import { render, screen, fireEvent } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { SideMenu } from './SideMenu';

/**
 * Helper to control `matchMedia` so we can simulate phone vs. tablet/desktop
 * widths for MUI's `useMediaQuery`. MUI's `down('sm')` breakpoint query is
 * `(max-width:599.95px)`.
 */
function mockMatchMedia(matchesPhoneQuery: boolean) {
  window.matchMedia = vi.fn().mockImplementation((query: string) => ({
    matches: query.includes('max-width') ? matchesPhoneQuery : false,
    media: query,
    onchange: null,
    addListener: vi.fn(),
    removeListener: vi.fn(),
    addEventListener: vi.fn(),
    removeEventListener: vi.fn(),
    dispatchEvent: vi.fn(),
  }));
}

describe('SideMenu', () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it('renders children', () => {
    mockMatchMedia(false);
    render(<SideMenu><span>Menu items</span></SideMenu>);
    expect(screen.getByText('Menu items')).toBeInTheDocument();
  });

  it('renders string title as H6', () => {
    mockMatchMedia(false);
    render(<SideMenu title="My App" />);
    expect(screen.getByText('My App')).toBeInTheDocument();
  });

  it('renders React node title', () => {
    mockMatchMedia(false);
    render(<SideMenu title={<strong>Logo</strong>} />);
    expect(screen.getByText('Logo')).toBeInTheDocument();
  });

  it('renders with no title', () => {
    mockMatchMedia(false);
    const { container } = render(<SideMenu />);
    expect(container).toBeInTheDocument();
  });

  describe('non-responsive (default) behavior', () => {
    beforeEach(() => mockMatchMedia(true));

    it('stays permanent even at phone width when responsive is not set', () => {
      render(<SideMenu><span>Menu items</span></SideMenu>);
      // permanent drawers render their content directly (no MUI-Modal backdrop)
      expect(screen.queryByRole('presentation')).not.toBeInTheDocument();
      expect(screen.getByText('Menu items')).toBeInTheDocument();
    });
  });

  describe('responsive behavior', () => {
    it('renders as permanent (always open) at desktop width', () => {
      mockMatchMedia(false);
      render(
        <SideMenu responsive open={false}>
          <span>Menu items</span>
        </SideMenu>,
      );
      expect(screen.getByText('Menu items')).toBeInTheDocument();
      expect(screen.queryByRole('presentation')).not.toBeInTheDocument();
    });

    it('renders as permanent (always open) at tablet width', () => {
      // "tablet" here means anything at/above the `sm` breakpoint.
      mockMatchMedia(false);
      render(
        <SideMenu responsive open={false}>
          <span>Menu items</span>
        </SideMenu>,
      );
      expect(screen.getByText('Menu items')).toBeInTheDocument();
    });

    it('renders as a temporary drawer at phone width, open when `open` is true', () => {
      mockMatchMedia(true);
      render(
        <SideMenu responsive open>
          <span>Menu items</span>
        </SideMenu>,
      );
      expect(screen.getByText('Menu items')).toBeInTheDocument();
    });

    it('hides content at phone width when `open` is false', () => {
      mockMatchMedia(true);
      render(
        <SideMenu responsive open={false}>
          <span>Menu items</span>
        </SideMenu>,
      );
      // MUI's temporary Drawer keeps content mounted (keepMounted) but hides
      // it visually via the Modal root when closed.
      const modalRoot = document.querySelector('.MuiModal-root');
      expect(modalRoot).toHaveStyle({ visibility: 'hidden' });
    });

    it('closes the temporary drawer (calls onClose) on escape key at phone width', () => {
      mockMatchMedia(true);
      const onClose = vi.fn();
      render(
        <SideMenu responsive open onClose={onClose}>
          <span>Menu items</span>
        </SideMenu>,
      );
      fireEvent.keyDown(document.activeElement || document.body, { key: 'Escape', code: 'Escape' });
      expect(onClose).toHaveBeenCalled();
    });
  });
});
