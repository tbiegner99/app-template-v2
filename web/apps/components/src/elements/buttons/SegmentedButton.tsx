import React from 'react';
import ToggleButton from '@mui/material/ToggleButton';
import ToggleButtonGroup from '@mui/material/ToggleButtonGroup';

export interface SegmentedButtonItem {
  key: string;
  label: React.ReactNode;
  disabled?: boolean;
}

export interface SegmentedButtonProps {
  value?: string;
  onChange?: (key: string) => void;
  items: SegmentedButtonItem[];
  fullWidth?: boolean;
  size?: 'small' | 'medium' | 'large';
  'aria-label'?: string;
  'data-id'?: string;
}

/** A single-choice group of joined buttons (the web counterpart of the mobile SegmentedButton). */
export const SegmentedButton: React.FC<SegmentedButtonProps> = ({
  value,
  onChange,
  items,
  fullWidth = false,
  size = 'medium',
  'aria-label': ariaLabel,
  'data-id': dataId,
}) => (
  <ToggleButtonGroup
    exclusive
    color="primary"
    value={value ?? null}
    size={size}
    fullWidth={fullWidth}
    aria-label={ariaLabel}
    data-id={dataId}
    // Exclusive groups report null when the selected segment is clicked again: keep the selection.
    onChange={(_, next: string | null) => {
      if (next !== null) onChange?.(next);
    }}
  >
    {items.map((it) => (
      <ToggleButton key={it.key} value={it.key} disabled={it.disabled} sx={{ textTransform: 'none' }}>
        {it.label}
      </ToggleButton>
    ))}
  </ToggleButtonGroup>
);

export default SegmentedButton;
