import React from 'react';
import Alert, { AlertColor } from '@mui/material/Alert';
import AlertTitle from '@mui/material/AlertTitle';
import styles from './AnnouncementBanner.module.css';

/** How serious a system announcement is; the wire values of the admin API. */
export type AnnouncementSeverity = 'ERROR' | 'WARNING' | 'INFO' | 'SUCCESS';

/** Each severity maps to the theme's matching semantic color (error, warning, info, success). */
const MUI_SEVERITY: Record<AnnouncementSeverity, AlertColor> = {
  ERROR: 'error',
  WARNING: 'warning',
  INFO: 'info',
  SUCCESS: 'success',
};

export interface AnnouncementBannerProps {
  severity: AnnouncementSeverity;
  title: string;
  /** Plain text. Rendered as text only, never as HTML. */
  message: string;
  'data-id'?: string;
}

/** One system announcement, styled by severity. Errors are announced assertively by assistive tech. */
export const AnnouncementBanner: React.FC<AnnouncementBannerProps> = ({
  severity,
  title,
  message,
  'data-id': dataId,
}) => (
  <Alert
    className={styles.banner}
    severity={MUI_SEVERITY[severity]}
    role={severity === 'ERROR' ? 'alert' : 'status'}
    data-id={dataId}
    data-severity={severity}
  >
    <AlertTitle className={styles.title}>{title}</AlertTitle>
    <div className={styles.message}>{message}</div>
  </Alert>
);

export interface AnnouncementItem {
  id: string;
  severity: AnnouncementSeverity;
  title: string;
  message: string;
}

export interface AnnouncementListProps {
  announcements: AnnouncementItem[];
  'data-id'?: string;
}

/** The announcements for a home page, in the order given. Renders nothing when there are none. */
export const AnnouncementList: React.FC<AnnouncementListProps> = ({ announcements, 'data-id': dataId }) => {
  if (announcements.length === 0) return null;
  return (
    <div className={styles.list} data-id={dataId ?? 'announcements'}>
      {announcements.map((a) => (
        <AnnouncementBanner key={a.id} severity={a.severity} title={a.title} message={a.message} data-id={`announcement-${a.id}`} />
      ))}
    </div>
  );
};
