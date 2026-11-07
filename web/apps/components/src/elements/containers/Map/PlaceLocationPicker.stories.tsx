import React, { useState } from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { PlaceLocationPicker, PlaceLocation } from './PlaceLocationPicker';

const meta: Meta<typeof PlaceLocationPicker> = {
  title: 'elements/containers/PlaceLocationPicker',
  component: PlaceLocationPicker,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof PlaceLocationPicker>;

export const NothingChosen: Story = {
  args: { height: 360 },
};

export const WithChosenPlace: Story = {
  args: { height: 360, value: { lat: 40.015, lng: -105.2705 }, radiusMeters: 300 },
};

export const ClickToChoose: Story = {
  render: () => {
    const [value, setValue] = useState<PlaceLocation | null>(null);
    return (
      <PlaceLocationPicker
        height={360}
        value={value}
        radiusMeters={200}
        defaultCenter={{ lat: 40.015, lng: -105.2705 }}
        onChange={setValue}
      />
    );
  },
};
