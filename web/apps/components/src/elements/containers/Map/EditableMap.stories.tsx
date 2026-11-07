import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { action } from 'storybook/actions';
import { EditableMap } from './EditableMap';

const meta: Meta<typeof EditableMap> = {
  title: 'elements/containers/EditableMap',
  component: EditableMap,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof EditableMap>;

export const Empty: Story = {
  args: {
    height: 500,
    center: [40.7484, -73.9857],
    zoom: 12,
    onChange: action('change'),
  },
};

export const WithInitialShapes: Story = {
  args: {
    height: 500,
    center: [40.7484, -73.9857],
    zoom: 12,
    markers: [{ id: 1, lat: 40.7484, lng: -73.9857, label: 'Empire State Building' }],
    paths: [
      {
        id: 'walk',
        points: [
          { lat: 40.7484, lng: -73.9857 },
          { lat: 40.7061, lng: -73.9969 },
        ],
      },
    ],
    polygons: [
      {
        id: 'zone',
        type: 'circle',
        center: { lat: 40.73, lng: -73.935 },
        radius: 500,
        unit: 'm',
      },
    ],
    onChange: action('change'),
  },
};

export const MarkersOnly: Story = {
  args: {
    height: 500,
    center: [40.7484, -73.9857],
    zoom: 12,
    allow: ['MARKER'],
    onChange: action('change'),
  },
};

export const PolygonsAndCirclesOnly: Story = {
  args: {
    height: 500,
    center: [40.7484, -73.9857],
    zoom: 12,
    allow: ['POLYGON', 'CIRCLE'],
    onChange: action('change'),
  },
};
