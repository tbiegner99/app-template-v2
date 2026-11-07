import React from 'react';
import { Box } from '@mui/material';
import { Palette } from '../../theme/Palette';

export interface TitledTextProps {
  /** Small-caps, letter-spaced caption above the value. */
  label: React.ReactNode;
  /** The value. */
  children: React.ReactNode;
  /** `critical` uses the error color (overdue, stale). */
  emphasis?: 'default' | 'critical';
  'data-id'?: string;
}

export const TitledText: React.FC<TitledTextProps> = ({
  label,
  children,
  emphasis = 'default',
  'data-id': dataId,
}) => {
  const critical = emphasis === 'critical';
  return (
    <Box data-id={dataId} data-emphasis={emphasis}>
      <Box
        component="div"
        sx={{
          fontSize: '0.6875rem',
          fontWeight: 600,
          letterSpacing: '0.08em',
          textTransform: 'uppercase',
          color: critical ? Palette.red[700] : Palette.navy[400],
        }}
      >
        {label}
      </Box>
      <Box
        component="div"
        sx={{
          fontSize: '1rem',
          fontWeight: critical ? 700 : 500,
          color: critical ? Palette.red[700] : 'text.primary',
        }}
      >
        {children}
      </Box>
    </Box>
  );
};
