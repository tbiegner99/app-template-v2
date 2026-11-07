import React from 'react';
import { render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { EditableMap } from './EditableMap';

describe('EditableMap', () => {
  it('renders the map container', () => {
    render(<EditableMap data-id="test-editable-map" />);
    expect(document.querySelector('[data-id="test-editable-map"]')).toBeInTheDocument();
    expect(document.querySelector('.leaflet-container')).toBeInTheDocument();
  });

  it('renders the geoman drawing toolbar', () => {
    const { container } = render(<EditableMap />);
    expect(container.querySelector('.leaflet-pm-toolbar')).toBeInTheDocument();
  });

  it('fires onChange with the initial markers, paths, and polygons on mount', () => {
    const onChange = vi.fn();
    render(
      <EditableMap
        onChange={onChange}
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
          { id: 'b', type: 'circle', center: { lat: 40.73, lng: -73.935 }, radius: 500, unit: 'm' },
        ]}
      />
    );

    expect(onChange).toHaveBeenCalled();
    const lastCall = onChange.mock.calls[onChange.mock.calls.length - 1][0];
    expect(lastCall.markers).toHaveLength(1);
    expect(lastCall.paths).toHaveLength(1);
    expect(lastCall.polygons).toHaveLength(1);
    expect(lastCall.markers[0]).toMatchObject({ id: 1, lat: 40.7484, lng: -73.9857 });
    expect(lastCall.polygons[0]).toMatchObject({ id: 'b', type: 'circle', radius: 500 });
  });

  it('shows draw controls for all shape types by default', () => {
    const { container } = render(<EditableMap />);
    expect(container.querySelector('.leaflet-pm-icon-marker')).toBeInTheDocument();
    expect(container.querySelector('.leaflet-pm-icon-polyline')).toBeInTheDocument();
    expect(container.querySelector('.leaflet-pm-icon-polygon')).toBeInTheDocument();
    expect(container.querySelector('.leaflet-pm-icon-circle')).toBeInTheDocument();
  });

  it('only shows draw controls for the shape types listed in allow', () => {
    const { container } = render(<EditableMap allow={['MARKER']} />);
    expect(container.querySelector('.leaflet-pm-icon-marker')).toBeInTheDocument();
    expect(container.querySelector('.leaflet-pm-icon-polyline')).not.toBeInTheDocument();
    expect(container.querySelector('.leaflet-pm-icon-polygon')).not.toBeInTheDocument();
    expect(container.querySelector('.leaflet-pm-icon-circle')).not.toBeInTheDocument();
  });
});
