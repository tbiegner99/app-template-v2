import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { LineChart } from './LineChart';

const meta: Meta<typeof LineChart> = {
  title: 'elements/charts/LineChart',
  component: LineChart,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof LineChart>;

export const Default: Story = {
  args: {
    xAxisLabel: 'Date',
    xLabels: ['2026-10-11', '2026-10-12', '2026-10-13', '2026-10-14'],
    series: [
      { id: 'free', label: 'Free', data: [4100, 4120, 4150, 4170] },
      { id: 'plus', label: 'Plus', data: [430, 432, null, 440] },
    ],
  },
};
