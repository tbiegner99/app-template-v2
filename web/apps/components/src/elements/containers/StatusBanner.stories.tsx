import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { StatusBanner } from './StatusBanner';

const meta: Meta<typeof StatusBanner> = {
  title: 'elements/containers/StatusBanner',
  component: StatusBanner,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof StatusBanner>;

export const Alert: Story = {
  args: {
    tone: 'alert',
    label: 'Alert · action needed',
    headline: "Alex Rivera hasn't checked in",
    subtext: 'Was due back at 2:00 PM · 47 min overdue',
  },
};

export const Active: Story = {
  args: { tone: 'active', label: 'Active', headline: 'Alex Rivera is out', subtext: 'Due back at 2:00 PM' },
};

export const Success: Story = {
  args: { tone: 'success', label: 'Safe', headline: 'Alex Rivera is safe', subtext: 'Checked in at 1:42 PM' },
};
