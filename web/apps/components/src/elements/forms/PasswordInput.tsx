import React, { useState } from 'react';
import IconButton from '@mui/material/IconButton';
import Visibility from '@mui/icons-material/Visibility';
import VisibilityOff from '@mui/icons-material/VisibilityOff';
import { TextInput, TextInputProps } from './TextInput';

export type PasswordInputProps = Omit<TextInputProps, 'type' | 'endAdornment'>;

export const PasswordInput: React.FC<PasswordInputProps> = (props: PasswordInputProps) => {
  const [visible, setVisible] = useState(false);
  return (
    <TextInput
      {...props}
      type={visible ? 'text' : 'password'}
      endAdornment={(
        <IconButton
          data-id={props['data-id'] ? `${props['data-id']}-toggle-visibility` : undefined}
          aria-label={visible ? 'Hide password' : 'Show password'}
          onClick={() => setVisible((v) => !v)}
          edge="end"
          tabIndex={-1}
        >
          {visible ? <VisibilityOff /> : <Visibility />}
        </IconButton>
      )}
    />
  );
};

export default PasswordInput;
