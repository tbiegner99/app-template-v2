import React, { useMemo } from 'react';
import { Box } from '@mui/material';
import { SxProps, Theme } from '@mui/material/styles';
import {
  Circle,
  MapContainer,
  Marker,
  Polygon,
  Polyline,
  Popup,
  TileLayer,
} from 'react-leaflet';
import L, { LatLngBoundsExpression, LatLngExpression, PathOptions } from 'leaflet';
import 'leaflet/dist/leaflet.css';
import markerIcon2x from 'leaflet/dist/images/marker-icon-2x.png';
import markerIcon from 'leaflet/dist/images/marker-icon.png';
import markerShadow from 'leaflet/dist/images/marker-shadow.png';

export const defaultIcon = L.icon({
  iconUrl: markerIcon,
  iconRetinaUrl: markerIcon2x,
  shadowUrl: markerShadow,
  iconSize: [25, 41],
  iconAnchor: [12, 41],
  popupAnchor: [1, -34],
});

export type MapMarkerVariant = 'default' | 'start' | 'last';

export interface MapMarker {
  id: string | number;
  lat: number;
  lng: number;
  label?: React.ReactNode;
  /** `start` is a hollow pin, `last` a filled pin; both are drawn with CSS (no image assets). */
  variant?: MapMarkerVariant;
}

const DEFAULT_TILE_URL = 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
const DEFAULT_LINKED_ATTRIBUTION =
  '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors';
const DEFAULT_PLAIN_ATTRIBUTION = '© OpenStreetMap contributors';

const PIN_SIZE = 18;

const variantIcons: Record<'start' | 'last', L.DivIcon> = {
  start: L.divIcon({
    className: '',
    html: `<span style="display:block;width:${PIN_SIZE}px;height:${PIN_SIZE}px;box-sizing:border-box;border-radius:50%;background:#fff;border:3px solid #2a3079"></span>`,
    iconSize: [PIN_SIZE, PIN_SIZE],
    iconAnchor: [PIN_SIZE / 2, PIN_SIZE / 2],
  }),
  last: L.divIcon({
    className: '',
    html: `<span style="display:block;width:${PIN_SIZE}px;height:${PIN_SIZE}px;box-sizing:border-box;border-radius:50%;background:#dc2626;border:3px solid #fff;box-shadow:0 0 0 2px #dc2626"></span>`,
    iconSize: [PIN_SIZE, PIN_SIZE],
    iconAnchor: [PIN_SIZE / 2, PIN_SIZE / 2],
  }),
};

const iconFor = (variant: MapMarkerVariant = 'default') =>
  variant === 'default' ? defaultIcon : variantIcons[variant];

export interface MapPath {
  id: string | number;
  points: Array<{ lat: number; lng: number }>;
  options?: PathOptions;
}

export type MapDistanceUnit = 'ft' | 'm' | 'km' | 'mi';

export interface MapVertexPolygon {
  id: string | number;
  type?: 'polygon';
  positions: Array<{ lat: number; lng: number }>;
  label?: React.ReactNode;
  options?: PathOptions;
}

export interface MapCirclePolygon {
  id: string | number;
  type: 'circle';
  center: { lat: number; lng: number };
  radius: number;
  unit?: MapDistanceUnit;
  label?: React.ReactNode;
  options?: PathOptions;
  showCenterMarker?: boolean;
}

export type MapPolygon = MapVertexPolygon | MapCirclePolygon;

export interface MapProps {
  markers?: MapMarker[];
  paths?: MapPath[];
  polygons?: MapPolygon[];
  center?: LatLngExpression;
  zoom?: number;
  height?: number | string;
  sx?: SxProps<Theme>;
  /** Tile URL template; defaults to OpenStreetMap. */
  tileUrl?: string;
  /**
   * Attribution text. With `showAttributionLink` (default) only a string is honored
   * (it may contain HTML links); without it the value is rendered as plain text.
   */
  attribution?: React.ReactNode;
  /** When false, no outbound `<a href>` is rendered: attribution is plain text and Leaflet's prefix link is removed. */
  showAttributionLink?: boolean;
  /**
   * Referrer policy for tile requests only (a per-image attribute, so it overrides the
   * document's). Defaults to `strict-origin`: tile servers such as OpenStreetMap refuse requests
   * without a Referer, and this sends the origin but never the path (safe for secret URLs).
   */
  tileReferrerPolicy?: ReferrerPolicy;
  'data-id'?: string;
}

const DEFAULT_PATH_OPTIONS: PathOptions = { color: '#1976d2', weight: 4 };
const DEFAULT_POLYGON_OPTIONS: PathOptions = {
  color: '#1976d2',
  weight: 2,
  fillOpacity: 0.2,
};

export const METERS_PER_UNIT: Record<MapDistanceUnit, number> = {
  m: 1,
  ft: 0.3048,
  km: 1000,
  mi: 1609.344,
};

export const toMeters = (radius: number, unit: MapDistanceUnit = 'mi') =>
  radius * METERS_PER_UNIT[unit];

const EARTH_RADIUS_METERS = 6378137;

const circleBoundsOffsets = (center: { lat: number; lng: number }, radiusMeters: number) => {
  const latOffset = (radiusMeters / EARTH_RADIUS_METERS) * (180 / Math.PI);
  const lngOffset =
    (radiusMeters / (EARTH_RADIUS_METERS * Math.cos((Math.PI * center.lat) / 180))) *
    (180 / Math.PI);
  return [
    [center.lat + latOffset, center.lng + lngOffset] as [number, number],
    [center.lat - latOffset, center.lng - lngOffset] as [number, number],
  ];
};

const DEFAULT_CENTER: LatLngExpression = [0, 0];
const DEFAULT_ZOOM = 2;
// Caps the zoom chosen when fitting to bounds so very close points don't zoom in excessively.
const MAX_FIT_ZOOM = 16;

export const Map: React.FC<MapProps> = ({
  markers = [],
  paths = [],
  polygons = [],
  center,
  zoom,
  height = '100%',
  sx,
  tileUrl = DEFAULT_TILE_URL,
  attribution,
  showAttributionLink = true,
  tileReferrerPolicy = 'strict-origin',
  'data-id': dataId = 'map',
}) => {
  const bounds = useMemo<LatLngBoundsExpression | null>(() => {
    const positions: [number, number][] = [
      ...markers.map((marker) => [marker.lat, marker.lng] as [number, number]),
      ...paths.flatMap((path) => path.points.map((pos) => [pos.lat, pos.lng] as [number, number])),
      ...polygons.flatMap((polygon) =>
        polygon.type === 'circle'
          ? circleBoundsOffsets(polygon.center, toMeters(polygon.radius, polygon.unit))
          : polygon.positions.map((pos) => [pos.lat, pos.lng] as [number, number])
      ),
    ];
    return positions.length > 0 ? positions : null;
  }, [markers, paths, polygons]);

  return (
    <Box data-id={dataId} sx={{ height, width: '100%', position: 'relative', ...sx }}>
      <MapContainer
        center={center ?? (bounds ? undefined : DEFAULT_CENTER)}
        zoom={zoom ?? (bounds ? undefined : DEFAULT_ZOOM)}
        bounds={!center && bounds ? bounds : undefined}
        boundsOptions={{ padding: [32, 32], maxZoom: MAX_FIT_ZOOM }}
        style={{ height: '100%', width: '100%' }}
        attributionControl={showAttributionLink}
      >
        <TileLayer
          attribution={
            showAttributionLink
              ? typeof attribution === 'string'
                ? attribution
                : DEFAULT_LINKED_ATTRIBUTION
              : ''
          }
          url={tileUrl}
          referrerPolicy={tileReferrerPolicy}
        />
        {paths.map((path) => (
          <Polyline
            key={path.id}
            positions={path.points.map((pos) => [pos.lat, pos.lng])}
            pathOptions={path.options ?? DEFAULT_PATH_OPTIONS}
          />
        ))}
        {polygons.map((polygon) =>
          polygon.type === 'circle' ? (
            <React.Fragment key={polygon.id}>
              <Circle
                center={[polygon.center.lat, polygon.center.lng]}
                radius={toMeters(polygon.radius, polygon.unit)}
                pathOptions={polygon.options ?? DEFAULT_POLYGON_OPTIONS}
              >
                {polygon.label ? <Popup>{polygon.label}</Popup> : null}
              </Circle>
              {polygon.showCenterMarker ? (
                <Marker position={[polygon.center.lat, polygon.center.lng]} icon={defaultIcon}>
                  {polygon.label ? <Popup>{polygon.label}</Popup> : null}
                </Marker>
              ) : null}
            </React.Fragment>
          ) : (
            <Polygon
              key={polygon.id}
              positions={polygon.positions.map((pos) => [pos.lat, pos.lng])}
              pathOptions={polygon.options ?? DEFAULT_POLYGON_OPTIONS}
            >
              {polygon.label ? <Popup>{polygon.label}</Popup> : null}
            </Polygon>
          )
        )}
        {markers.map((marker) => (
          <Marker key={marker.id} position={[marker.lat, marker.lng]} icon={iconFor(marker.variant)}>
            {marker.label ? <Popup>{marker.label}</Popup> : null}
          </Marker>
        ))}
      </MapContainer>
      {showAttributionLink ? null : (
        <Box
          data-id={`${dataId}-attribution`}
          sx={{
            position: 'absolute',
            right: 0,
            bottom: 0,
            zIndex: 1000,
            px: 0.75,
            fontSize: '0.6875rem',
            backgroundColor: 'rgba(255,255,255,0.8)',
            color: '#333',
          }}
        >
          {attribution ?? DEFAULT_PLAIN_ATTRIBUTION}
        </Box>
      )}
    </Box>
  );
};
