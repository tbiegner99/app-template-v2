import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { PieChart } from './PieChart';

const meta: Meta<typeof PieChart> = {
  title: 'elements/charts/PieChart',
  component: PieChart,
  tags: ['autodocs'],
  args: {
    otherLabel: 'Other',
    slices: [
      { id: 'ios', label: 'iOS', value: 412 },
      { id: 'android', label: 'Android', value: 301 },
    ],
  },
};

export default meta;
type Story = StoryObj<typeof PieChart>;

export const Default: Story = {};
export const Drillable: Story = { args: { onSliceClick: () => undefined } };
export const DrilledIn: Story = {
  args: {
    onBack: () => undefined,
    backLabel: 'Back',
    caption: 'iOS versions',
    slices: [
      { id: '17.5', label: '17.5', value: 250 },
      { id: '16.7', label: '16.7', value: 120 },
      { id: '', label: 'Unknown', value: 42 },
    ],
  },
};
