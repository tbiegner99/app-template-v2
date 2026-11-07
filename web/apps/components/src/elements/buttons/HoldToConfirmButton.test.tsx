import React from 'react';
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { DEFAULT_HOLD_MS, HoldToConfirmButton } from './HoldToConfirmButton';

const HINT = 'Press and hold for two seconds';

function setup(props: Partial<React.ComponentProps<typeof HoldToConfirmButton>> = {}) {
  const onConfirmed = vi.fn();
  cleanup(); // a test may set up several buttons in turn; only one may be in the document
  render(
    <HoldToConfirmButton onConfirmed={onConfirmed} hint={HINT} {...props}>
      Hold to start
    </HoldToConfirmButton>,
  );
  return { onConfirmed, button: screen.getByRole('button') };
}

const advance = (ms: number) => act(() => void vi.advanceTimersByTime(ms));

describe('HoldToConfirmButton', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('confirms exactly once after a full hold', () => {
    const { button, onConfirmed } = setup();
    fireEvent.pointerDown(button);
    advance(DEFAULT_HOLD_MS - 100);
    expect(onConfirmed).not.toHaveBeenCalled();
    advance(100);
    expect(onConfirmed).toHaveBeenCalledTimes(1);

    advance(5000);
    expect(onConfirmed).toHaveBeenCalledTimes(1);
    fireEvent.pointerUp(button);
    expect(onConfirmed).toHaveBeenCalledTimes(1);
  });

  it('does nothing on a click or a hold that ends early', () => {
    const { button, onConfirmed } = setup();
    fireEvent.pointerDown(button);
    advance(1500);
    fireEvent.pointerUp(button);
    advance(5000);
    fireEvent.click(button, { detail: 1 });
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('cancels when the pointer leaves, is cancelled, or focus is lost', () => {
    for (const cancel of [fireEvent.pointerLeave, fireEvent.pointerCancel, fireEvent.blur]) {
      const { button, onConfirmed } = setup();
      fireEvent.pointerDown(button);
      advance(1500);
      cancel(button);
      advance(5000);
      expect(onConfirmed).not.toHaveBeenCalled();
    }
  });

  it('starts every hold from zero', () => {
    const { button, onConfirmed } = setup();
    fireEvent.pointerDown(button);
    advance(1500);
    fireEvent.pointerUp(button);
    fireEvent.pointerDown(button);
    advance(1500);
    expect(onConfirmed).not.toHaveBeenCalled();
    advance(600);
    expect(onConfirmed).toHaveBeenCalledTimes(1);
  });

  it('can be held with the keyboard (Space or Enter) and ignores key repeat', () => {
    for (const key of [' ', 'Enter']) {
      const { button, onConfirmed } = setup();
      fireEvent.keyDown(button, { key });
      advance(1000);
      fireEvent.keyDown(button, { key, repeat: true });
      advance(900);
      expect(onConfirmed).not.toHaveBeenCalled();
      advance(200);
      expect(onConfirmed).toHaveBeenCalledTimes(1);
      fireEvent.keyUp(button, { key });
    }
  });

  it('releasing a key early cancels the keyboard hold', () => {
    const { button, onConfirmed } = setup();
    fireEvent.keyDown(button, { key: ' ' });
    advance(1500);
    fireEvent.keyUp(button, { key: ' ' });
    advance(5000);
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('ignores other keys', () => {
    const { button, onConfirmed } = setup();
    fireEvent.keyDown(button, { key: 'a' });
    advance(5000);
    fireEvent.keyUp(button, { key: 'a' });
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('switching tab cancels a hold in progress', () => {
    const { button, onConfirmed } = setup();
    fireEvent.pointerDown(button);
    advance(1500);
    Object.defineProperty(document, 'visibilityState', { value: 'hidden', configurable: true });
    act(() => void document.dispatchEvent(new Event('visibilitychange')));
    Object.defineProperty(document, 'visibilityState', { value: 'visible', configurable: true });
    advance(5000);
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('honours a custom hold duration', () => {
    const { button, onConfirmed } = setup({ holdMs: 500 });
    fireEvent.pointerDown(button);
    advance(500);
    expect(onConfirmed).toHaveBeenCalledTimes(1);
  });

  it('disabled: ignores a full hold and says why', () => {
    const { button, onConfirmed } = setup({ disabled: true, disabledMessage: 'No signal' });
    fireEvent.pointerDown(button);
    advance(5000);
    expect(onConfirmed).not.toHaveBeenCalled();
    expect(button).toBeDisabled();
    expect(screen.getByRole('status')).toHaveTextContent('No signal');
  });

  it('becoming disabled mid-hold cancels it', () => {
    const onConfirmed = vi.fn();
    const { rerender } = render(
      <HoldToConfirmButton onConfirmed={onConfirmed} hint={HINT}>
        Hold
      </HoldToConfirmButton>,
    );
    fireEvent.pointerDown(screen.getByRole('button'));
    advance(1500);
    rerender(
      <HoldToConfirmButton onConfirmed={onConfirmed} hint={HINT} disabled>
        Hold
      </HoldToConfirmButton>,
    );
    advance(5000);
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('unmounting mid-hold never confirms', () => {
    const onConfirmed = vi.fn();
    const { unmount } = render(
      <HoldToConfirmButton onConfirmed={onConfirmed} hint={HINT}>
        Hold
      </HoldToConfirmButton>,
    );
    fireEvent.pointerDown(screen.getByRole('button'));
    advance(1500);
    unmount();
    advance(5000);
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('uses the latest onConfirmed when the hold completes', () => {
    const first = vi.fn();
    const second = vi.fn();
    const { rerender } = render(
      <HoldToConfirmButton onConfirmed={first} hint={HINT}>
        Hold
      </HoldToConfirmButton>,
    );
    fireEvent.pointerDown(screen.getByRole('button'));
    advance(1000);
    rerender(
      <HoldToConfirmButton onConfirmed={second} hint={HINT}>
        Hold
      </HoldToConfirmButton>,
    );
    advance(1000);
    expect(first).not.toHaveBeenCalled();
    expect(second).toHaveBeenCalledTimes(1);
  });

  it('exposes the hint to screen readers and marks the tone and hold state', () => {
    const { button } = setup({ tone: 'success' });
    expect(button).toHaveAccessibleDescription(HINT);
    expect(button).toHaveAttribute('data-tone', 'success');
    expect(button).toHaveAttribute('data-holding', 'false');
    fireEvent.pointerDown(button);
    expect(button).toHaveAttribute('data-holding', 'true');
  });

  it('a screen-reader activation (a click with no pointer press) asks the host, and a real click does not', () => {
    const onAccessibleConfirm = vi.fn();
    const { button, onConfirmed } = setup({ onAccessibleConfirm });
    fireEvent.click(button, { detail: 1 });
    expect(onAccessibleConfirm).not.toHaveBeenCalled();
    fireEvent.click(button, { detail: 0 });
    expect(onAccessibleConfirm).toHaveBeenCalledTimes(1);
    expect(onConfirmed).not.toHaveBeenCalled();
  });

  it('a screen-reader activation without a host alternative, or while disabled, does nothing', () => {
    const { button, onConfirmed } = setup();
    fireEvent.click(button, { detail: 0 });
    expect(onConfirmed).not.toHaveBeenCalled();

    const onAccessibleConfirm = vi.fn();
    const disabled = setup({ disabled: true, onAccessibleConfirm });
    fireEvent.click(disabled.button, { detail: 0 });
    expect(onAccessibleConfirm).not.toHaveBeenCalled();
  });

  it('passes a data-id through and renders the icon', () => {
    const { button } = setup({ 'data-id': 'hold-button', icon: <svg data-testid="icon" /> });
    expect(button).toHaveAttribute('data-id', 'hold-button');
    expect(screen.getByTestId('icon')).toBeInTheDocument();
  });
});
