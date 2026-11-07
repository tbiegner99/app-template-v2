import React, { useState } from 'react';
import { Meta } from '@storybook/react';
import { SegmentedButton } from './SegmentedButton';

const meta: Meta = {
  title: 'elements/buttons/SegmentedButton',
  tags: ['autodocs'],
};

export default meta;

const items = [
  { key: 'me', label: 'Me' },
  { key: 'contacts', label: 'Contacts' },
  { key: 'list', label: 'List' },
];

export const Basic = () => {
  const [value, setValue] = useState('me');
  return <SegmentedButton aria-label="Recipient" items={items} value={value} onChange={setValue} />;
};

export const FullWidthSmall = () => {
  const [value, setValue] = useState('contacts');
  return <SegmentedButton aria-label="Recipient" items={items} value={value} onChange={setValue} fullWidth size="small" />;
};

export const WithDisabledSegment = () => {
  const [value, setValue] = useState('me');
  const withDisabled = items.map((it) => (it.key === 'list' ? { ...it, disabled: true } : it));
  return <SegmentedButton aria-label="Recipient" items={withDisabled} value={value} onChange={setValue} />;
};
