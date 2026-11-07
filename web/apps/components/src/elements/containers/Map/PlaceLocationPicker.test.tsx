import React from 'react';
import { fireEvent, render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { PlaceLocationPicker } from './PlaceLocationPicker';

describe('PlaceLocationPicker', () => {
  it('renders an empty map with no marker or circle until a point is chosen', () => {
    const { container } = render(<PlaceLocationPicker data-id="picker" />);
    expect(document.querySelector('[data-id="picker"]')).toBeInTheDocument();
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(0);
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(0);
  });

  it('shows a marker and a circle for the chosen center', () => {
    const { container } = render(<PlaceLocationPicker value={{ lat: 40.015, lng: -105.27 }} radiusMeters={250} />);
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(1);
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(1);
  });

  it('draws no circle for a zero radius', () => {
    const { container } = render(<PlaceLocationPicker value={{ lat: 40, lng: -105 }} radiusMeters={0} />);
    expect(container.querySelectorAll('.leaflet-marker-icon').length).toBe(1);
    expect(container.querySelectorAll('svg path.leaflet-interactive').length).toBe(0);
  });

  it('reports the clicked point through onChange', () => {
    const onChange = vi.fn();
    const { container } = render(<PlaceLocationPicker defaultCenter={{ lat: 40, lng: -105 }} onChange={onChange} />);
    const map = container.querySelector('.leaflet-container') as HTMLElement;

    fireEvent.click(map, { clientX: 10, clientY: 10 });

    expect(onChange).toHaveBeenCalledTimes(1);
    const point = onChange.mock.calls[0][0];
    expect(typeof point.lat).toBe('number');
    expect(typeof point.lng).toBe('number');
  });
});
