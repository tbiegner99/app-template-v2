import React from 'react';
import { render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect } from 'vitest';
import { Map } from './Map';

describe('Map', () => {
  it('renders without markers', () => {
    render(<Map data-id="test-map" />);
    expect(document.querySelector('[data-id="test-map"]')).toBeInTheDocument();
  });

  it('renders a marker for each entry in markers', () => {
    const { container } = render(
      <Map
        markers={[
          { id: 1, lat: 40.7128, lng: -74.006, label: 'New York' },
          { id: 2, lat: 34.0522, lng: -118.2437, label: 'Los Angeles' },
        ]}
      />
    );
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(2);
  });

  it('renders a line for each entry in paths', () => {
    const { container } = render(
      <Map
        paths={[
          {
            id: 'a',
            points: [
              { lat: 40.7128, lng: -74.006 },
              { lat: 34.0522, lng: -118.2437 },
            ],
          },
          {
            id: 'b',
            points: [
              { lat: 47.6062, lng: -122.3321 },
              { lat: 37.7749, lng: -122.4194 },
            ],
          },
        ]}
      />
    );
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(2);
  });

  it('renders a polygon overlay for each polygon', () => {
    const { container } = render(
      <Map
        polygons={[
          {
            id: 'a',
            positions: [
              { lat: 40.78, lng: -73.97 },
              { lat: 40.75, lng: -74.0 },
              { lat: 40.7, lng: -74.0 },
            ],
          },
          {
            id: 'b',
            positions: [
              { lat: 40.73, lng: -73.99 },
              { lat: 40.68, lng: -73.93 },
              { lat: 40.62, lng: -73.94 },
            ],
          },
        ]}
      />
    );
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(2);
  });

  it('renders a circle polygon for each circle regardless of distance unit', () => {
    const { container } = render(
      <Map
        polygons={[
          { id: 'a', type: 'circle', center: { lat: 40.78, lng: -73.97 }, radius: 500, unit: 'm' },
          { id: 'b', type: 'circle', center: { lat: 40.73, lng: -73.99 }, radius: 1, unit: 'mi' },
          { id: 'c', type: 'circle', center: { lat: 40.7, lng: -74.0 }, radius: 2500, unit: 'ft' },
        ]}
      />
    );
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(3);
  });

  it('defaults a circle polygon radius to miles when unit is omitted', () => {
    const { container } = render(
      <Map
        polygons={[{ id: 'a', type: 'circle', center: { lat: 40.78, lng: -73.97 }, radius: 1 }]}
      />
    );
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(1);
  });

  it('renders a center marker for a circle polygon when showCenterMarker is true', () => {
    const { container } = render(
      <Map
        polygons={[
          {
            id: 'a',
            type: 'circle',
            center: { lat: 40.78, lng: -73.97 },
            radius: 1,
            showCenterMarker: true,
          },
        ]}
      />
    );
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(1);
  });

  it('does not render a center marker for a circle polygon by default', () => {
    const { container } = render(
      <Map
        polygons={[{ id: 'a', type: 'circle', center: { lat: 40.78, lng: -73.97 }, radius: 1 }]}
      />
    );
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(0);
  });

  it('renders a mix of vertex polygons and circle polygons', () => {
    const { container } = render(
      <Map
        polygons={[
          {
            id: 'a',
            positions: [
              { lat: 40.78, lng: -73.97 },
              { lat: 40.75, lng: -74.0 },
              { lat: 40.7, lng: -74.0 },
            ],
          },
          { id: 'b', type: 'circle', center: { lat: 40.73, lng: -73.99 }, radius: 500, unit: 'm' },
        ]}
      />
    );
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(2);
  });

  it('renders markers, paths, and polygons together', () => {
    const { container } = render(
      <Map
        markers={[{ id: 1, lat: 40.7484, lng: -73.9857, label: 'Start' }]}
        paths={[
          {
            id: 'a',
            points: [
              { lat: 40.7484, lng: -73.9857 },
              { lat: 40.7061, lng: -73.9969 },
            ],
          },
        ]}
        polygons={[
          {
            id: 'b',
            positions: [
              { lat: 40.78, lng: -73.97 },
              { lat: 40.75, lng: -74.0 },
              { lat: 40.7, lng: -74.0 },
            ],
          },
        ]}
      />
    );
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(1);
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(2);
  });

  it('uses the OpenStreetMap tiles and a linked attribution by default', () => {
    const { container } = render(<Map />);
    expect(container.querySelector('.leaflet-control-attribution a')).toBeInTheDocument();
    expect(container.querySelector('img.leaflet-tile')?.getAttribute('src')).toContain('tile.openstreetmap.org');
  });

  it('loads tiles from a custom tileUrl', () => {
    const { container } = render(<Map tileUrl="https://tiles.example.test/{z}/{x}/{y}.png" />);
    expect(container.querySelector('img.leaflet-tile')?.getAttribute('src')).toContain('tiles.example.test');
  });

  it('with showAttributionLink=false renders plain-text attribution and no anchors', () => {
    const { container } = render(
      <Map
        data-id="plain-map"
        showAttributionLink={false}
        attribution="© Tiles by us"
        markers={[{ id: 1, lat: 1, lng: 1, label: 'Somewhere' }]}
      />
    );
    expect(container.querySelector('.leaflet-control-attribution')).toBeNull();
    // Leaflet's zoom buttons are href="#" anchors; nothing may point outside the page.
    const hrefs = Array.from(container.querySelectorAll('a')).map((a) => a.getAttribute('href'));
    expect(hrefs.every((h) => h === '#')).toBe(true);
    expect(document.querySelector('[data-id="plain-map-attribution"]')).toHaveTextContent('© Tiles by us');
  });

  it('falls back to the default plain-text attribution', () => {
    render(<Map data-id="plain-map" showAttributionLink={false} />);
    expect(document.querySelector('[data-id="plain-map-attribution"]')).toHaveTextContent(
      'OpenStreetMap contributors'
    );
  });

  it('draws start and last markers as CSS pins, not marker images', () => {
    const { container } = render(
      <Map
        markers={[
          { id: 's', lat: 1, lng: 1, variant: 'start' },
          { id: 'l', lat: 2, lng: 2, variant: 'last' },
          { id: 'd', lat: 3, lng: 3 },
        ]}
      />
    );
    const icons = container.querySelectorAll('.leaflet-marker-icon');
    expect(icons.length).toBe(3);
    const pins = container.querySelectorAll('.leaflet-div-icon, .leaflet-marker-icon:not(img)');
    expect(pins.length).toBeGreaterThanOrEqual(2);
    expect(container.querySelectorAll('img.leaflet-marker-icon').length).toBe(1);
  });

  it('applies tileReferrerPolicy to tile requests only', () => {
    const { container } = render(<Map tileReferrerPolicy="strict-origin" />);
    const tile = container.querySelector('img.leaflet-tile') as HTMLImageElement;
    expect(tile.referrerPolicy).toBe('strict-origin');
  });

  it('sends the origin as referrer on tile requests by default (OSM tile policy)', () => {
    const { container } = render(<Map />);
    const tile = container.querySelector('img.leaflet-tile') as HTMLImageElement;
    expect(tile.referrerPolicy).toBe('strict-origin');
  });
});
