import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { StatTile } from './StatTile';

const meta: Meta<typeof StatTile> = {
  title: 'elements/charts/StatTile',
  component: StatTile,
  tags: ['autodocs'],
  args: { label: 'New users', value: '410' },
};

export default meta;
type Story = StoryObj<typeof StatTile>;

export const NoComparison: Story = {};
export const Up: Story = { args: { change: { current: 410, previous: 365, goodDirection: 'up', comparedTo: 'vs previous 6 months' } } };
export const DownIsGood: Story = {
  args: { label: 'Delivery failures', value: '8', change: { current: 8, previous: 11, goodDirection: 'down', comparedTo: 'vs previous 6 months' } },
};
