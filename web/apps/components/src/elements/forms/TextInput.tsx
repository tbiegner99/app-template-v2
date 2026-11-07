import React from 'react';
import TextField from '@mui/material/TextField';
import { FormElementProps } from './Form';

import { useFormElement } from './useFormElement';

export interface TextInputProps extends FormElementProps<string> {
  placeholder?: string;
  type?: string;
  multiline?: boolean;
  rows?: number;
  helperText?: string;
  label?: string;
  size?: 'small' | 'medium';
  disabled?: boolean;
  endAdornment?: React.ReactNode;
  /** Force the error (red outline) state, e.g. for an error found outside form validation. */
  error?: boolean;
  /** HTML autocomplete attribute, e.g. 'off' to stop the browser filling the field. */
  autoComplete?: string;
  /** Which on-screen keyboard mobile browsers show, e.g. 'numeric' or 'tel'. */
  inputMode?: React.HTMLAttributes<HTMLInputElement>['inputMode'];
}

export const TextInput: React.FC<TextInputProps> = (props: TextInputProps) => {
  const { value, onChange, shouldShowError, errorMessage } = useFormElement<string>(props);
  const { endAdornment, inputMode, ...rest } = props;
  return (
    <TextField
      variant="outlined"
      {...rest}
      fullWidth
      error={Boolean(props.error) || shouldShowError}
      helperText={shouldShowError ? errorMessage : props.helperText}
      value={typeof props.value === 'undefined' ? value : props.value}
      onChange={(event) => onChange(event.target.value)}
      slotProps={{
        ...(endAdornment ? { input: { endAdornment } } : {}),
        ...(inputMode ? { htmlInput: { inputMode } } : {}),
      }}
    />
  );
};

export default TextInput;
