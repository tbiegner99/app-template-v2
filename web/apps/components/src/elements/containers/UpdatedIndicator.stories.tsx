import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { UpdatedIndicator } from './UpdatedIndicator';

const meta: Meta<typeof UpdatedIndicator> = {
  title: 'elements/containers/UpdatedIndicator',
  component: UpdatedIndicator,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof UpdatedIndicator>;

export const Live: Story = {
  render: () => <UpdatedIndicator updatedAt={performance.now()} live />,
};

export const NotLive: Story = {
  render: () => <UpdatedIndicator updatedAt={performance.now() - 95_000} />,
};
