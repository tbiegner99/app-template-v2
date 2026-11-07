import React, { useEffect, useRef } from 'react';
import { Box } from '@mui/material';
import { SxProps, Theme } from '@mui/material/styles';
import L, { LatLngExpression } from 'leaflet';
import 'leaflet/dist/leaflet.css';
import '@geoman-io/leaflet-geoman-free';
import '@geoman-io/leaflet-geoman-free/dist/leaflet-geoman.css';
import { defaultIcon, MapMarker, MapPath, MapPolygon, toMeters } from './Map';

export interface EditableMapValue {
  markers: MapMarker[];
  paths: MapPath[];
  polygons: MapPolygon[];
}

export type EditableMapShapeType = 'MARKER' | 'PATH' | 'POLYGON' | 'CIRCLE';

const ALL_SHAPE_TYPES: EditableMapShapeType[] = ['MARKER', 'PATH', 'POLYGON', 'CIRCLE'];

export interface EditableMapProps {
  markers?: MapMarker[];
  paths?: MapPath[];
  polygons?: MapPolygon[];
  allow?: EditableMapShapeType[];
  onChange?: (value: EditableMapValue) => void;
  center?: LatLngExpression;
  zoom?: number;
  height?: number | string;
  sx?: SxProps<Theme>;
  'data-id'?: string;
}

interface LayerMeta {
  id: string | number;
  label?: React.ReactNode;
}

const DEFAULT_CENTER: LatLngExpression = [0, 0];
const DEFAULT_ZOOM = 13;

let nextGeneratedId = 1;
const generateId = () => `drawn-${Date.now()}-${nextGeneratedId++}`;

export const EditableMap: React.FC<EditableMapProps> = ({
  markers = [],
  paths = [],
  polygons = [],
  allow = ALL_SHAPE_TYPES,
  onChange,
  center,
  zoom = DEFAULT_ZOOM,
  height = '100%',
  sx,
  'data-id': dataId = 'editable-map',
}) => {
  const containerRef = useRef<HTMLDivElement>(null);
  const onChangeRef = useRef(onChange);
  onChangeRef.current = onChange;
  const allowRef = useRef(allow);
  allowRef.current = allow;

  useEffect(() => {
    if (!containerRef.current) return;

    const allowed = allowRef.current;
    const map = L.map(containerRef.current).setView(center ?? DEFAULT_CENTER, zoom);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution:
        '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
    }).addTo(map);

    map.pm.addControls({
      position: 'topleft',
      drawMarker: allowed.includes('MARKER'),
      drawPolyline: allowed.includes('PATH'),
      drawPolygon: allowed.includes('POLYGON'),
      drawCircle: allowed.includes('CIRCLE'),
      drawCircleMarker: false,
      drawRectangle: false,
      drawText: false,
      editMode: true,
      dragMode: true,
      removalMode: true,
      cutPolygon: false,
      rotateMode: false,
    });

    const layerMeta = new WeakMap<L.Layer, LayerMeta>();

    const emitChange = () => {
      const nextMarkers: MapMarker[] = [];
      const nextPaths: MapPath[] = [];
      const nextPolygons: MapPolygon[] = [];

      map.eachLayer((layer) => {
        const meta = layerMeta.get(layer);
        if (layer instanceof L.Marker) {
          const { lat, lng } = layer.getLatLng();
          nextMarkers.push({ id: meta?.id ?? generateId(), lat, lng, label: meta?.label });
        } else if (layer instanceof L.Circle) {
          const c = layer.getLatLng();
          nextPolygons.push({
            id: meta?.id ?? generateId(),
            type: 'circle',
            center: { lat: c.lat, lng: c.lng },
            radius: layer.getRadius(),
            unit: 'm',
            label: meta?.label,
          });
        } else if (layer instanceof L.Polygon) {
          const ring = (layer.getLatLngs()[0] as L.LatLng[]).map((ll) => ({
            lat: ll.lat,
            lng: ll.lng,
          }));
          nextPolygons.push({ id: meta?.id ?? generateId(), positions: ring, label: meta?.label });
        } else if (layer instanceof L.Polyline) {
          const points = (layer.getLatLngs() as L.LatLng[]).map((ll) => ({
            lat: ll.lat,
            lng: ll.lng,
          }));
          nextPaths.push({ id: meta?.id ?? generateId(), points });
        }
      });

      onChangeRef.current?.({ markers: nextMarkers, paths: nextPaths, polygons: nextPolygons });
    };

    const trackLayer = (layer: L.Layer, meta?: LayerMeta) => {
      if (meta) layerMeta.set(layer, meta);
      layer.on('pm:edit pm:dragend pm:markerdragend pm:update', emitChange);
    };

    markers.forEach((marker) => {
      const layer = L.marker([marker.lat, marker.lng], { icon: defaultIcon }).addTo(map);
      trackLayer(layer, { id: marker.id, label: marker.label });
    });

    paths.forEach((path) => {
      const layer = L.polyline(
        path.points.map((pt) => [pt.lat, pt.lng]),
        path.options
      ).addTo(map);
      trackLayer(layer, { id: path.id });
    });

    polygons.forEach((polygon) => {
      const layer =
        polygon.type === 'circle'
          ? L.circle([polygon.center.lat, polygon.center.lng], {
              radius: toMeters(polygon.radius, polygon.unit),
              ...polygon.options,
            }).addTo(map)
          : L.polygon(
              polygon.positions.map((pt) => [pt.lat, pt.lng]),
              polygon.options
            ).addTo(map);
      trackLayer(layer, { id: polygon.id, label: polygon.label });
    });

    map.on('pm:create', (e) => {
      trackLayer(e.layer, { id: generateId() });
      emitChange();
    });
    map.on('pm:remove', emitChange);

    emitChange();

    return () => {
      map.remove();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return <Box data-id={dataId} ref={containerRef} sx={{ height, width: '100%', ...sx }} />;
};
