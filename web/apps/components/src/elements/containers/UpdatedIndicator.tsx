import React, { useEffect, useState } from 'react';
import { Box } from '@mui/material';
import { useI18n } from '../../context';
import { Palette } from '../../theme/Palette';
import { componentTranslations } from '../i18n/componentTranslations';

export interface UpdatedIndicatorProps {
  /** Monotonic milliseconds (performance.now()) when the data arrived. */
  updatedAt: number;
  /** Show the pulsing dot. */
  live?: boolean;
  /** Injectable monotonic clock for tests; defaults to performance.now. */
  now?: () => number;
  /** How often to re-render, default 1000 ms. */
  tickMs?: number;
  'data-id'?: string;
}

const defaultNow = () => performance.now();

export const UpdatedIndicator: React.FC<UpdatedIndicatorProps> = ({
  updatedAt,
  live = false,
  now = defaultNow,
  tickMs = 1000,
  'data-id': dataId = 'updated-indicator',
}) => {
  const { dictionary } = useI18n();
  const [current, setCurrent] = useState<number>(() => now());

  useEffect(() => {
    setCurrent(now());
    const handle = setInterval(() => setCurrent(now()), tickMs);
    return () => clearInterval(handle);
  }, [now, tickMs, updatedAt]);

  const seconds = Math.max(0, Math.floor((current - updatedAt) / 1000));
  const text = (() => {
    const t = (key: string, count?: number) =>
      dictionary.translate(key, { count }, { fallback: componentTranslations[key].replace('{{count}}', String(count)) });
    if (seconds < 5) return t('components.updatedIndicator.justNow');
    if (seconds < 60) return t('components.updatedIndicator.secondsAgo', seconds);
    const minutes = Math.floor(seconds / 60);
    if (minutes < 60) return t('components.updatedIndicator.minutesAgo', minutes);
    return t('components.updatedIndicator.hoursAgo', Math.floor(minutes / 60));
  })();

  return (
    <Box
      data-id={dataId}
      sx={{
        display: 'inline-flex',
        alignItems: 'center',
        gap: 0.75,
        fontSize: '0.75rem',
        color: Palette.navy[400],
        '@keyframes cbPulse': {
          '0%': { opacity: 1 },
          '50%': { opacity: 0.3 },
          '100%': { opacity: 1 },
        },
      }}
    >
      {live ? (
        <Box
          aria-hidden
          data-id={`${dataId}-dot`}
          sx={{
            width: 8,
            height: 8,
            borderRadius: '50%',
            backgroundColor: Palette.green[500],
            animation: 'cbPulse 2s ease-in-out infinite',
            '@media (prefers-reduced-motion: reduce)': { animation: 'none' },
          }}
        />
      ) : null}
      <span>{text}</span>
    </Box>
  );
};
