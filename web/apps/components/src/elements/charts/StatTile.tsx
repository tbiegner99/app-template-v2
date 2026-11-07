import React from 'react';
import { Box, Typography } from '@mui/material';
import { TrendingDownIcon, TrendingFlatIcon, TrendingUpIcon } from '../icons/Icons';

export interface StatChange {
  current: number;
  previous: number;
  /** Which direction is good news; the other direction is shown as a warning. Neutral by default. */
  goodDirection?: 'up' | 'down';
  /** Spoken/visible description, e.g. "vs previous 6 months". */
  comparedTo: string;
}

export interface StatTileProps {
  label: string;
  /** Already formatted for display (counts, percentages, or "n/a"). */
  value: string;
  /** Omit for figures with no prior period. */
  change?: StatChange;
  /** Small supporting text under the value, inside the tile (for example "2 / 10"). */
  detail?: React.ReactNode;
  'data-id'?: string;
}

type Direction = 'up' | 'down' | 'flat';

const directionOf = (current: number, previous: number): Direction =>
  current > previous ? 'up' : current < previous ? 'down' : 'flat';

/** A headline figure with an optional change versus the prior period. */
export const StatTile: React.FC<StatTileProps> = ({ label, value, change, detail, 'data-id': dataId = 'stat-tile' }) => {
  const dir = change ? directionOf(change.current, change.previous) : undefined;
  const good = change?.goodDirection;
  const tone = !dir || dir === 'flat' || !good ? 'text.secondary' : dir === good ? 'success.main' : 'error.main';
  const Icon = dir === 'up' ? TrendingUpIcon : dir === 'down' ? TrendingDownIcon : TrendingFlatIcon;
  // Rounded to one decimal so a difference of two percentages never shows float noise (3.6 - 4.1).
  const delta = change ? Math.round((change.current - change.previous) * 10) / 10 : 0;

  return (
    <Box
      data-id={dataId}
      sx={{ display: 'flex', flexDirection: 'column', gap: 0.5, p: 2, borderRadius: 1, backgroundColor: 'background.paper', border: 1, borderColor: 'divider', height: '100%' }}
    >
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography variant="h4" component="p" data-id={`${dataId}-value`}>
        {value}
      </Typography>
      {detail ? (
        <Typography variant="caption" color="text.secondary" component="div" data-id={`${dataId}-detail`}>
          {detail}
        </Typography>
      ) : null}
      {change ? (
        <Box data-id={`${dataId}-change`} data-direction={dir} sx={{ display: 'flex', alignItems: 'center', gap: 0.5, color: tone }}>
          <Icon fontSize="small" aria-hidden />
          <Typography variant="caption">
            {delta > 0 ? '+' : ''}
            {delta} {change.comparedTo}
          </Typography>
        </Box>
      ) : null}
    </Box>
  );
};
