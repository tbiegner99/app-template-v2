import React from 'react';
import { Meta, StoryObj } from '@storybook/react';
import { Map } from './Map';

const meta: Meta<typeof Map> = {
  title: 'elements/containers/Map',
  component: Map,
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof Map>;

export const Empty: Story = {
  args: {
    height: 400,
  },
};

export const WithMarkers: Story = {
  args: {
    height: 400,
    markers: [
      { id: 1, lat: 40.7128, lng: -74.006, label: 'New York' },
      { id: 2, lat: 34.0522, lng: -118.2437, label: 'Los Angeles' },
      { id: 3, lat: 41.8781, lng: -87.6298, label: 'Chicago' },
    ],
  },
};

export const WithPaths: Story = {
  args: {
    height: 400,
    paths: [
      {
        id: 'east-coast',
        points: [
          { lat: 40.7128, lng: -74.006 },
          { lat: 39.9526, lng: -75.1652 },
          { lat: 38.9072, lng: -77.0369 },
          { lat: 37.5407, lng: -77.436 },
        ],
      },
      {
        id: 'west-coast',
        points: [
          { lat: 47.6062, lng: -122.3321 },
          { lat: 45.5152, lng: -122.6784 },
          { lat: 37.7749, lng: -122.4194 },
          { lat: 34.0522, lng: -118.2437 },
        ],
        options: { color: '#c2410c', weight: 4 },
      },
    ],
  },
};

export const WithPolygons: Story = {
  args: {
    height: 400,
    polygons: [
      {
        id: 'manhattan',
        label: 'Manhattan (approx.)',
        positions: [
          { lat: 40.7791, lng: -73.9707 },
          { lat: 40.7484, lng: -74.0084 },
          { lat: 40.7014, lng: -74.0154 },
          { lat: 40.7003, lng: -73.9721 },
          { lat: 40.7484, lng: -73.9327 },
        ],
      },
      {
        id: 'brooklyn',
        label: 'Brooklyn (approx.)',
        options: { color: '#c2410c', fillOpacity: 0.15 },
        positions: [
          { lat: 40.7304, lng: -73.9903 },
          { lat: 40.6892, lng: -73.9327 },
          { lat: 40.6217, lng: -73.9442 },
          { lat: 40.6503, lng: -74.0203 },
        ],
      },
    ],
  },
};

export const WithCircles: Story = {
  args: {
    height: 400,
    polygons: [
      {
        id: 'downtown',
        type: 'circle',
        label: '1 mile radius (default unit)',
        center: { lat: 40.7484, lng: -73.9857 },
        radius: 1,
      },
      {
        id: 'zone-2',
        type: 'circle',
        label: '500m radius',
        center: { lat: 40.73, lng: -73.935 },
        radius: 500,
        unit: 'm',
        options: { color: '#c2410c', fillOpacity: 0.2 },
      },
    ],
  },
};

export const CircleWithCenterMarker: Story = {
  args: {
    height: 400,
    polygons: [
      {
        id: 'downtown',
        type: 'circle',
        label: '1 mile radius',
        center: { lat: 40.7484, lng: -73.9857 },
        radius: 1,
        showCenterMarker: true,
      },
    ],
  },
};

export const MarkersPathsAndPolygons: Story = {
  args: {
    height: 400,
    markers: [
      { id: 1, lat: 40.7484, lng: -73.9857, label: 'Empire State Building' },
      { id: 2, lat: 40.7061, lng: -73.9969, label: 'Brooklyn Bridge' },
    ],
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
        id: 'manhattan',
        label: 'Manhattan (approx.)',
        positions: [
          { lat: 40.7791, lng: -73.9707 },
          { lat: 40.7484, lng: -74.0084 },
          { lat: 40.7014, lng: -74.0154 },
          { lat: 40.7003, lng: -73.9721 },
          { lat: 40.7484, lng: -73.9327 },
        ],
      },
      {
        id: 'zone-2',
        type: 'circle',
        label: '500m radius',
        center: { lat: 40.73, lng: -73.935 },
        radius: 500,
        unit: 'm',
        options: { color: '#c2410c', fillOpacity: 0.2 },
      },
    ],
  },
};

export const RouteWithStartAndLastPins: Story = {
  args: {
    height: 400,
    showAttributionLink: false,
    paths: [
      {
        id: 'route',
        points: [
          { lat: 47.6, lng: -122.3 },
          { lat: 47.61, lng: -122.31 },
          { lat: 47.62, lng: -122.32 },
        ],
      },
    ],
    markers: [
      { id: 'start', lat: 47.6, lng: -122.3, variant: 'start' },
      { id: 'last', lat: 47.62, lng: -122.32, variant: 'last' },
    ],
  },
};
