import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { GroupedBarChart } from './GroupedBarChart';

const meta: Meta<typeof GroupedBarChart> = {
  title: 'elements/charts/GroupedBarChart',
  component: GroupedBarChart,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof GroupedBarChart>;

export const Default: Story = {
  args: {
    groupAxisLabel: 'Month',
    groups: ['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct'],
    series: [
      { id: 'executed', label: 'Completed', data: [14, 9, 12, 8, 11, 3] },
      { id: 'normal', label: 'Pending', data: [380, 360, 410, 395, 402, 91] },
    ],
  },
};
