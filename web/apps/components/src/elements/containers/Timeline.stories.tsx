import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { Timeline } from './Timeline';

const meta: Meta<typeof Timeline> = {
  title: 'elements/containers/Timeline',
  component: Timeline,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof Timeline>;

export const Default: Story = {
  args: {
    items: [
      { id: 3, time: '2:05 PM', title: 'Alert triggered', detail: 'No check-in by 2:00 PM', tone: 'alert' },
      { id: 2, time: '1:15 PM', title: 'Time added', detail: '+30 min' },
      { id: 1, time: '12:30 PM', title: 'Started' },
    ],
  },
};

export const Empty: Story = { args: { items: [] } };
