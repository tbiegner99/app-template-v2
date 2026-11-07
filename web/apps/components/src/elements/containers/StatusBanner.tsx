import React from 'react';
import { Box } from '@mui/material';
import { Palette } from '../../theme/Palette';

export type StatusBannerTone = 'alert' | 'active' | 'success';

export interface StatusBannerProps {
  tone: StatusBannerTone;
  /** Small-caps state word, e.g. "Alert · action needed". Always rendered so state never relies on color alone. */
  label: React.ReactNode;
  headline: React.ReactNode;
  subtext?: React.ReactNode;
  'data-id'?: string;
}

const tones: Record<StatusBannerTone, { background: string; rule: string; label: string; text: string }> = {
  alert: { background: Palette.red[50], rule: Palette.red[600], label: Palette.red[700], text: Palette.red[900] },
  active: { background: Palette.navy[50], rule: Palette.navy[700], label: Palette.navy[600], text: Palette.navy[900] },
  success: { background: Palette.green[50], rule: Palette.green[600], label: Palette.green[700], text: Palette.green[900] },
};

export const StatusBanner: React.FC<StatusBannerProps> = ({
  tone,
  label,
  headline,
  subtext,
  'data-id': dataId,
}) => {
  const c = tones[tone];
  return (
    <Box
      role="status"
      aria-live="polite"
      data-id={dataId}
      data-tone={tone}
      sx={{
        backgroundColor: c.background,
        borderBottom: `3px solid ${c.rule}`,
        color: c.text,
        px: 2,
        py: 2,
      }}
    >
      <Box
        sx={{
          color: c.label,
          fontSize: '0.75rem',
          fontWeight: 700,
          letterSpacing: '0.08em',
          textTransform: 'uppercase',
        }}
      >
        {label}
      </Box>
      <Box sx={{ fontSize: '1.375rem', fontWeight: 700, lineHeight: 1.25, mt: 0.5 }}>{headline}</Box>
      {subtext ? <Box sx={{ fontSize: '0.9375rem', mt: 0.5 }}>{subtext}</Box> : null}
    </Box>
  );
};
