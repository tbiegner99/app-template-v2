import React from 'react';
import MuiSlider from '@mui/material/Slider';

export interface SliderProps {
  /** The current value. The slider never edits it itself. */
  value: number;
  onChange: (value: number) => void;
  min: number;
  max: number;
  step?: number;
  /** Accessible name; a slider has no visible text of its own. */
  label: string;
  /** Text for assistive technology, e.g. "250 m"; defaults to the number. */
  valueText?: (value: number) => string;
  disabled?: boolean;
  'data-id'?: string;
}

/** A single-thumb slider for choosing a number in a range (e.g. a circle's radius). */
export const Slider: React.FC<SliderProps> = ({
  value,
  onChange,
  min,
  max,
  step = 1,
  label,
  valueText,
  disabled = false,
  'data-id': dataId,
}) => (
  <MuiSlider
    data-id={dataId}
    value={Math.min(max, Math.max(min, value))}
    min={min}
    max={max}
    step={step}
    disabled={disabled}
    aria-label={label}
    getAriaValueText={valueText}
    onChange={(_event, next) => onChange(Array.isArray(next) ? next[0] : next)}
  />
);

export default Slider;
