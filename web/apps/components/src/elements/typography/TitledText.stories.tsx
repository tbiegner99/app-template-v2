import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { TitledText } from './TitledText';

const meta: Meta<typeof TitledText> = {
  title: 'elements/typography/TitledText',
  component: TitledText,
  tags: ['autodocs'],
  args: { label: 'Expected back', children: '2:00 PM', emphasis: 'default' },
  argTypes: { emphasis: { control: { type: 'radio' }, options: ['default', 'critical'] } },
};

export default meta;
type Story = StoryObj<typeof TitledText>;

export const Default: Story = {};

export const Critical: Story = {
  args: { label: 'Last seen', children: '47 min ago', emphasis: 'critical' },
};
