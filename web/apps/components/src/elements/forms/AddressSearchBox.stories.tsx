import React from 'react';
import { Meta } from '@storybook/react';
import { action } from 'storybook/actions';
import { AddressSearchBox, AddressSuggestion } from './AddressSearchBox';

const meta: Meta = {
  title: 'elements/forms/AddressSearchBox',
  tags: ['autodocs'],
};
export default meta;

const fixtures: AddressSuggestion[] = [
  { id: '1', label: '1600 Pennsylvania Avenue NW', detail: 'Washington, DC, United States', latitude: 38.8977, longitude: -77.0365 },
  { id: '2', label: '1 Infinite Loop', detail: 'Cupertino, CA, United States', latitude: 37.3318, longitude: -122.0312 },
];

const texts = {
  label: 'Search for an address',
  placeholder: 'Type an address',
  loading: 'Searching…',
  noMatches: 'No matches. Try a different address, or place the pin on the map.',
  offline: 'You are offline. Place the pin on the map instead.',
  unavailable: 'Address search is not available right now.',
  rateLimited: 'You are searching too fast. Wait a moment and try again.',
  noLocation: 'That address has no location. Try another.',
};

export const Default = () => (
  <AddressSearchBox
    texts={texts}
    search={async () => fixtures}
    onSelect={action('onSelect')}
  />
);
