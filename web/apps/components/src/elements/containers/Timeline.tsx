import React from 'react';
import { Box, Typography } from '@mui/material';
import ErrorOutline from '@mui/icons-material/ErrorOutlined';

export interface TimelineItem {
  id: string | number;
  time: React.ReactNode;
  title: React.ReactNode;
  detail?: React.ReactNode;
  tone?: 'default' | 'alert' | 'success' | 'info';
  /** Draws a red exclamation circle in place of the dot, for an entry that must stand out. */
  marker?: 'warning';
}

export interface TimelineProps {
  /** Rendered in the order given; newest-first is the caller's job. */
  items: TimelineItem[];
  'data-id'?: string;
}

export const Timeline: React.FC<TimelineProps> = ({ items, 'data-id': dataId = 'timeline' }) => {
  if (items.length === 0) {
    return null;
  }
  return (
    <Box
      component="ol"
      data-id={dataId}
      sx={{ listStyle: 'none', m: 0, p: 0, position: 'relative' }}
    >
      {items.map((item, index) => {
        const dot =
          item.tone === 'alert'
            ? 'error.main'
            : item.tone === 'success'
              ? 'success.main'
              : item.tone === 'info'
                ? 'info.main'
                : 'primary.main';
        const isLast = index === items.length - 1;
        return (
          <Box
            component="li"
            key={item.id}
            data-id={`${dataId}-item-${item.id}`}
            data-tone={item.tone ?? 'default'}
            sx={{ display: 'flex', gap: 1.5, position: 'relative', pb: isLast ? 0 : 2 }}
          >
            <Box sx={{ position: 'relative', width: 12, flexShrink: 0 }}>
              {item.marker === 'warning' ? (
                <ErrorOutline
                  aria-hidden
                  data-id={`${dataId}-marker-${item.id}`}
                  sx={{ width: 16, height: 16, ml: '-2px', mt: '2px', color: 'error.main' }}
                />
              ) : (
                <Box
                  aria-hidden
                  sx={{
                    width: 12,
                    height: 12,
                    borderRadius: '50%',
                    backgroundColor: dot,
                    mt: '4px',
                  }}
                />
              )}
              {!isLast ? (
                <Box
                  aria-hidden
                  sx={{
                    position: 'absolute',
                    left: 5,
                    top: 18,
                    bottom: -16,
                    width: 2,
                    backgroundColor: 'divider',
                  }}
                />
              ) : null}
            </Box>
            <Box sx={{ minWidth: 0 }}>
              <Typography variant="caption" color="text.secondary" component="div">
                {item.time}
              </Typography>
              <Typography
                variant="subtitle2"
                component="div"
                color={item.tone === 'alert' ? 'error.main' : 'text.primary'}
              >
                {item.title}
              </Typography>
              {item.detail ? (
                <Typography variant="body2" color="text.secondary" component="div">
                  {item.detail}
                </Typography>
              ) : null}
            </Box>
          </Box>
        );
      })}
    </Box>
  );
};
