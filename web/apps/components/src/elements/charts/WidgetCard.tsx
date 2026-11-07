import React from 'react';
import { Box, Button, CircularProgress, Typography } from '@mui/material';
import { Card } from '../containers/Card';
import { RefreshIcon } from '../icons/Icons';

export type WidgetStatus = 'loading' | 'error' | 'empty' | 'ready';

export interface WidgetCardProps {
  title: React.ReactNode;
  /** Controls (view toggle) on the right of the title row. Kept in the empty and error states so a view that fails can be switched away from. */
  actions?: React.ReactNode;
  status: WidgetStatus;
  /** Text for each non-ready state; the caller owns translation. */
  loadingLabel: string;
  emptyLabel: string;
  errorLabel: string;
  retryLabel: string;
  onRetry?: () => void;
  children?: React.ReactNode;
  'data-id'?: string;
}

/**
 * A dashboard widget frame. Each widget owns its own loading, empty and error-with-retry state, so
 * one failing data source never blanks the rest of the page (FR-014, SC-007).
 */
export const WidgetCard: React.FC<WidgetCardProps> = ({
  title,
  actions,
  status,
  loadingLabel,
  emptyLabel,
  errorLabel,
  retryLabel,
  onRetry,
  children,
  'data-id': dataId = 'widget',
}) => (
  <Card margin={0} sx={{ height: '100%' }}>
    <Box
      data-id={dataId}
      data-status={status}
      sx={{ display: 'flex', flexDirection: 'column', gap: 2, minHeight: 240 }}
    >
      <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 1, flexWrap: 'wrap' }}>
        <Typography variant="h6" component="h2">
          {title}
        </Typography>
        {status === 'loading' ? null : actions}
      </Box>
      {status === 'loading' ? (
        <Box
          role="status"
          aria-live="polite"
          sx={{ display: 'flex', alignItems: 'center', gap: 1, color: 'text.secondary', flex: 1, justifyContent: 'center' }}
        >
          <CircularProgress size={20} />
          <Typography variant="body2">{loadingLabel}</Typography>
        </Box>
      ) : null}
      {status === 'empty' ? (
        <Box sx={{ display: 'flex', flex: 1, alignItems: 'center', justifyContent: 'center', color: 'text.secondary' }}>
          <Typography variant="body2" data-id={`${dataId}-empty`}>
            {emptyLabel}
          </Typography>
        </Box>
      ) : null}
      {status === 'error' ? (
        <Box
          role="alert"
          sx={{ display: 'flex', flex: 1, flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 1 }}
        >
          <Typography variant="body2" color="error" data-id={`${dataId}-error`}>
            {errorLabel}
          </Typography>
          {onRetry ? (
            <Button size="small" startIcon={<RefreshIcon />} onClick={onRetry} data-id={`${dataId}-retry`}>
              {retryLabel}
            </Button>
          ) : null}
        </Box>
      ) : null}
      {status === 'ready' ? children : null}
    </Box>
  </Card>
);
