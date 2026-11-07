import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { WidgetCard } from './WidgetCard';

const meta: Meta<typeof WidgetCard> = {
  title: 'elements/charts/WidgetCard',
  component: WidgetCard,
  tags: ['autodocs'],
  args: {
    title: 'Devices by OS',
    status: 'ready',
    loadingLabel: 'Loading…',
    emptyLabel: 'No data yet',
    errorLabel: 'Could not load this chart',
    retryLabel: 'Retry',
    children: <p>Chart goes here</p>,
  },
};

export default meta;
type Story = StoryObj<typeof WidgetCard>;

export const Ready: Story = {};
export const Loading: Story = { args: { status: 'loading' } };
export const Empty: Story = { args: { status: 'empty' } };
export const Error: Story = { args: { status: 'error', onRetry: () => undefined } };
