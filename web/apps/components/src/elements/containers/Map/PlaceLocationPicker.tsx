import React, { useEffect } from 'react';
import { Box } from '@mui/material';
import { SxProps, Theme } from '@mui/material/styles';
import { Circle, MapContainer, Marker, TileLayer, useMap, useMapEvents } from 'react-leaflet';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { defaultIcon } from './Map';

export interface PlaceLocation {
  lat: number;
  lng: number;
}

export interface PlaceLocationPickerProps {
  /** The chosen center, or null/undefined when none has been picked yet. */
  value?: PlaceLocation | null;
  /** Circle radius drawn around the chosen center, in meters. Ignored while no center is chosen. */
  radiusMeters?: number;
  /** Called with the clicked point; the picker never edits `value` itself. */
  onChange?: (location: PlaceLocation) => void;
  /** Where to start when nothing is chosen yet. */
  defaultCenter?: PlaceLocation;
  /** Tile URL template; defaults to OpenStreetMap. */
  tileUrl?: string;
  height?: number | string;
  sx?: SxProps<Theme>;
  'data-id'?: string;
}

const DEFAULT_TILE_URL = 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
const ATTRIBUTION = '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors';
const WIDE_DEFAULT: PlaceLocation = { lat: 20, lng: 0 };
const WIDE_ZOOM = 2;
const PLACE_ZOOM = 15;
const MAX_ZOOM = 18;
const MIN_FIT_ZOOM = 3;

const ClickHandler: React.FC<{ onChange?: (location: PlaceLocation) => void }> = ({ onChange }) => {
  useMapEvents({
    click: (e) => onChange?.({ lat: e.latlng.lat, lng: e.latlng.lng }),
  });
  return null;
};

/** A zoom at which a circle of `radius` meters is about 200px across (the same framing as the mobile event page). */
export function zoomForRadius(radius: number, lat: number): number {
  const metersPerPixel = (2 * Math.max(radius, 1)) / 200;
  const zoom = Math.log2((156543.03392 * Math.cos((lat * Math.PI) / 180)) / metersPerPixel);
  return Math.min(MAX_ZOOM, Math.max(MIN_FIT_ZOOM, Math.round(zoom)));
}

/**
 * Keeps the view on the chosen point when it is set from outside the map (e.g. loading an existing place), or on the
 * default center when nothing is chosen and the default arrives after the map was drawn (e.g. a browser location fix).
 * The zoom frames the circle. When the radius grows past the edge of the view, the view widens to hold it again.
 */
const Recenter: React.FC<{ value?: PlaceLocation | null; defaultCenter?: PlaceLocation; radiusMeters?: number }> = ({
  value,
  defaultCenter,
  radiusMeters,
}) => {
  const map = useMap();
  const target = value ?? defaultCenter;
  const lat = target?.lat;
  const lng = target?.lng;
  const fitZoom = lat === undefined ? PLACE_ZOOM : radiusMeters ? zoomForRadius(radiusMeters, lat) : PLACE_ZOOM;

  useEffect(() => {
    if (lat === undefined || lng === undefined) return;
    const wide = map.getZoom() <= WIDE_ZOOM;
    if (wide || !map.getBounds().contains([lat, lng])) {
      map.setView([lat, lng], wide ? fitZoom : Math.max(map.getZoom(), fitZoom));
    }
    // Only a new point moves the view; the radius is handled below.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [map, lat, lng]);

  useEffect(() => {
    if (lat === undefined || lng === undefined || !radiusMeters || !value) return;
    const circle = L.latLng(lat, lng).toBounds(radiusMeters * 2);
    if (!map.getBounds().contains(circle)) map.fitBounds(circle, { padding: [16, 16] });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [map, radiusMeters]);
  return null;
};

/**
 * A map on which the user clicks a point to choose where a place is. The chosen point is shown as a
 * marker with a circle of `radiusMeters` around it. Address search is intentionally not offered.
 */
export const PlaceLocationPicker: React.FC<PlaceLocationPickerProps> = ({
  value,
  radiusMeters,
  onChange,
  defaultCenter,
  tileUrl = DEFAULT_TILE_URL,
  height = 320,
  sx,
  'data-id': dataId = 'place-location-picker',
}) => {
  const start = value ?? defaultCenter ?? WIDE_DEFAULT;
  const zoom =
    value || defaultCenter
      ? radiusMeters
        ? zoomForRadius(radiusMeters, start.lat)
        : PLACE_ZOOM
      : WIDE_ZOOM;
  return (
    <Box data-id={dataId} sx={{ height, width: '100%', position: 'relative', ...sx }}>
      <MapContainer center={[start.lat, start.lng]} zoom={zoom} style={{ height: '100%', width: '100%' }}>
        <TileLayer attribution={ATTRIBUTION} url={tileUrl} referrerPolicy="strict-origin" />
        <ClickHandler onChange={onChange} />
        <Recenter value={value} defaultCenter={defaultCenter} radiusMeters={radiusMeters} />
        {value ? (
          <>
            <Marker position={[value.lat, value.lng]} icon={defaultIcon} />
            {radiusMeters && radiusMeters > 0 ? (
              <Circle
                center={[value.lat, value.lng]}
                radius={radiusMeters}
                pathOptions={{ color: '#1976d2', weight: 2, fillOpacity: 0.2 }}
              />
            ) : null}
          </>
        ) : null}
      </MapContainer>
    </Box>
  );
};
