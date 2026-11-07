import React from 'react';
import { Meta } from '@storybook/react';
import { AnnouncementList } from './AnnouncementBanner';

const meta: Meta = {
  title: 'elements/notifications/AnnouncementBanner',
  tags: ['autodocs'],
};

export default meta;

export const AllSeverities = () => (
  <div style={{ padding: 16, maxWidth: 560 }}>
    <AnnouncementList
      announcements={[
        { id: '1', severity: 'ERROR', title: 'Check-ins are delayed', message: 'We are investigating. Your events are still tracked.' },
        { id: '2', severity: 'WARNING', title: 'Maintenance tonight', message: 'The app may be unavailable\nbetween 9 and 10 pm.' },
        { id: '3', severity: 'SUCCESS', title: 'Back to normal', message: 'Delays have been resolved.' },
        { id: '4', severity: 'INFO', title: 'New: quick plans', message: 'Set up an event in seconds.' },
      ]}
    />
  </div>
);
