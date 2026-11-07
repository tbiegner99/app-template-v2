import React, { useState } from 'react';
import { Meta } from '@storybook/react';
import { InlineEdit } from './InlineEdit';

const meta: Meta = {
  title: 'elements/forms/InlineEdit',
  tags: ['autodocs'],
};

export default meta;

export const Basic = () => {
  const [value, setValue] = useState('Check on me');
  return <InlineEdit aria-label="Rename" value={value} onChange={setValue} placeholder="Untitled" />;
};

export const Empty = () => {
  const [value, setValue] = useState('');
  return <InlineEdit aria-label="Rename" value={value} onChange={setValue} placeholder="Group 1" />;
};
