import React, { useCallback, useEffect, useId, useRef, useState } from 'react';
import ButtonBase from '@mui/material/ButtonBase';
import styles from './HoldToConfirmButton.module.css';

/** What a hold-to-confirm button asks for, which picks its colour: `danger` starts something urgent or destructive, `success` confirms or undoes it. */
export type HoldTone = 'danger' | 'success';

/** How long a deliberate hold lasts before it counts (about two seconds). */
export const DEFAULT_HOLD_MS = 2000;

export interface HoldToConfirmButtonProps {
  /** The label inside the button. */
  children: React.ReactNode;
  /** Called once when a hold completes. */
  onConfirmed: () => void;
  /** How long the press must last. */
  holdMs?: number;
  /** Greys the button out and ignores presses; `disabledMessage` says why. */
  disabled?: boolean;
  disabledMessage?: string;
  tone?: HoldTone;
  icon?: React.ReactNode;
  /** The one-line instruction read after the label by screen readers (for example "Press and hold for two seconds"). */
  hint: string;
  /**
   * The screen-reader alternative to holding. A click that is not a real pointer press (assistive technology activating
   * the control) calls this instead of confirming; the host must ask the user to confirm before acting. Left out, such a
   * click does nothing.
   */
  onAccessibleConfirm?: () => void;
  'data-id'?: string;
}

/**
 * A button that only acts after being pressed and held for `holdMs`, with the mouse, a finger or the keyboard (hold
 * Space or Enter). A click, or a hold that ends early, does nothing. While held it fills from the left so the user can
 * see how much longer to hold; letting go, moving off the button, losing focus or switching tab cancels the attempt.
 *
 * `onConfirmed` is called once per completed hold; a hold that carries on cannot confirm twice.
 */
export const HoldToConfirmButton: React.FC<HoldToConfirmButtonProps> = ({
  children,
  onConfirmed,
  holdMs = DEFAULT_HOLD_MS,
  disabled = false,
  disabledMessage,
  tone = 'danger',
  icon,
  hint,
  onAccessibleConfirm,
  'data-id': dataId,
}) => {
  const hintId = useId();
  const [holding, setHolding] = useState(false);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const onConfirmedRef = useRef(onConfirmed);
  onConfirmedRef.current = onConfirmed;

  const clear = useCallback(() => {
    if (timer.current !== null) {
      clearTimeout(timer.current);
      timer.current = null;
    }
  }, []);

  const cancel = useCallback(() => {
    clear();
    setHolding(false);
  }, [clear]);

  const start = useCallback(() => {
    if (disabled || timer.current !== null) return;
    setHolding(true);
    timer.current = setTimeout(() => {
      timer.current = null;
      onConfirmedRef.current();
    }, holdMs);
  }, [disabled, holdMs]);

  useEffect(() => cancel, [cancel]);
  useEffect(() => {
    if (disabled) cancel();
  }, [disabled, cancel]);
  useEffect(() => {
    const onHide = () => {
      if (document.visibilityState === 'hidden') cancel();
    };
    document.addEventListener('visibilitychange', onHide);
    return () => document.removeEventListener('visibilitychange', onHide);
  }, [cancel]);

  const onKeyDown = (e: React.KeyboardEvent) => {
    if (e.key !== ' ' && e.key !== 'Enter') return;
    // The hold is the activation: keep the browser from also clicking on key-down (Enter) or key-up (Space).
    e.preventDefault();
    if (!e.repeat) start();
  };
  const onKeyUp = (e: React.KeyboardEvent) => {
    if (e.key !== ' ' && e.key !== 'Enter') return;
    e.preventDefault();
    cancel();
  };

  // A real mouse or touch press has a click count of at least 1; a click with none comes from assistive technology.
  const onClick = (e: React.MouseEvent) => {
    if (disabled || e.detail !== 0) return;
    onAccessibleConfirm?.();
  };

  return (
    <div className={styles.root}>
      <ButtonBase
        className={styles.button}
        data-tone={tone}
        data-holding={holding}
        data-id={dataId}
        disabled={disabled}
        aria-describedby={hintId}
        style={{ ['--hold-ms' as string]: `${holdMs}ms` }}
        onPointerDown={start}
        onPointerUp={cancel}
        onPointerLeave={cancel}
        onPointerCancel={cancel}
        onBlur={cancel}
        onContextMenu={(e) => e.preventDefault()}
        onKeyDown={onKeyDown}
        onKeyUp={onKeyUp}
        onClick={onClick}
        focusRipple={false}
        disableRipple
      >
        <span className={styles.fill} aria-hidden="true" />
        <span className={styles.label}>
          {icon}
          <span>{children}</span>
        </span>
      </ButtonBase>
      <span id={hintId} className={styles.hint}>
        {hint}
      </span>
      {disabled && disabledMessage ? (
        <span className={styles.disabledMessage} role="status">
          {disabledMessage}
        </span>
      ) : null}
    </div>
  );
};
