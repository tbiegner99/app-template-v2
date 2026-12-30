import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../palette.dart';

/// A single pin dropped on the map.
class MapMarkerData {
  final Object id;
  final LatLng position;
  final Widget? label;

  const MapMarkerData({required this.id, required this.position, this.label});
}

/// A single line connecting a series of points, drawn independently of any
/// other path on the map.
class MapPathData {
  final Object id;
  final List<LatLng> points;
  final Color color;
  final double width;

  const MapPathData({
    required this.id,
    required this.points,
    this.color = const Color(0xFF3C5E8E),
    this.width = 4,
  });
}

enum MapDistanceUnit { ft, m, km, mi }

const Map<MapDistanceUnit, double> _metersPerUnit = {
  MapDistanceUnit.m: 1,
  MapDistanceUnit.ft: 0.3048,
  MapDistanceUnit.km: 1000,
  MapDistanceUnit.mi: 1609.344,
};

double distanceToMeters(double radius, MapDistanceUnit unit) =>
    radius * _metersPerUnit[unit]!;

/// A polygon overlay: either an arbitrary vertex shape or a circle defined by
/// a center point and a radius in a chosen unit.
sealed class MapPolygonData {
  final Object id;
  final Widget? label;
  final Color color;
  final Color fillColor;

  const MapPolygonData({
    required this.id,
    this.label,
    this.color = const Color(0xFF3C5E8E),
    this.fillColor = const Color(0x333C5E8E),
  });
}

class MapVertexPolygonData extends MapPolygonData {
  final List<LatLng> positions;

  const MapVertexPolygonData({
    required super.id,
    required this.positions,
    super.label,
    super.color,
    super.fillColor,
  });
}

class MapCirclePolygonData extends MapPolygonData {
  final LatLng center;
  final double radius;
  final MapDistanceUnit unit;
  final bool showCenterMarker;

  const MapCirclePolygonData({
    required super.id,
    required this.center,
    required this.radius,
    this.unit = MapDistanceUnit.mi,
    this.showCenterMarker = false,
    super.label,
    super.color,
    super.fillColor,
  });
}

/// Renders markers, paths, and polygon/circle overlays on top of OpenStreetMap
/// tiles. Mirrors the web `Map` component in
/// web/apps/components/src/elements/containers/Map/Map.tsx.
class AppMap extends StatelessWidget {
  final List<MapMarkerData> markers;
  final List<MapPathData> paths;
  final List<MapPolygonData> polygons;
  final LatLng? center;
  final double? zoom;

  /// Fixed height for the map. When omitted, the map expands to fill
  /// whatever space its parent gives it (e.g. inside an [Expanded] or
  /// [SizedBox]) instead of defaulting to a fixed size.
  final double? height;

  const AppMap({
    super.key,
    this.markers = const [],
    this.paths = const [],
    this.polygons = const [],
    this.center,
    this.zoom,
    this.height,
  });

  /// Caps the zoom chosen when fitting to bounds so that points that are very
  /// close together don't zoom the map in until the area is unrecognizable.
  static const double _maxFitZoom = 16;

  LatLngBounds? _bounds() {
    final points = <LatLng>[
      ...markers.map((m) => m.position),
      ...paths.expand((p) => p.points),
      ...polygons.expand(
        (polygon) => switch (polygon) {
          MapVertexPolygonData() => polygon.positions,
          MapCirclePolygonData() => _circleBoundsPoints(polygon),
        },
      ),
    ];
    return points.isEmpty ? null : LatLngBounds.fromPoints(points);
  }

  /// A bounds with zero width or height (e.g. a single point, or several
  /// coincident points) can't be fit to a finite zoom level.
  static bool _hasArea(LatLngBounds bounds) =>
      bounds.north != bounds.south && bounds.east != bounds.west;

  static List<LatLng> _circleBoundsPoints(MapCirclePolygonData circle) {
    const earthRadiusMeters = 6378137.0;
    final radiusMeters = distanceToMeters(circle.radius, circle.unit);
    final latOffset = (radiusMeters / earthRadiusMeters) * (180 / math.pi);
    final lngOffset =
        (radiusMeters /
            (earthRadiusMeters * math.cos(circle.center.latitudeInRad))) *
        (180 / math.pi);
    return [
      LatLng(
        circle.center.latitude + latOffset,
        circle.center.longitude + lngOffset,
      ),
      LatLng(
        circle.center.latitude - latOffset,
        circle.center.longitude - lngOffset,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bounds = _bounds();
    final fittableBounds = bounds != null && _hasArea(bounds) ? bounds : null;

    final map = FlutterMap(
      options: MapOptions(
        initialCenter: center ?? bounds?.center ?? const LatLng(0, 0),
        initialZoom: zoom ?? (bounds == null ? 2 : 13),
        initialCameraFit: center == null && fittableBounds != null
            ? CameraFit.bounds(
                bounds: fittableBounds,
                padding: const EdgeInsets.all(32),
                maxZoom: _maxFitZoom,
              )
            : null,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'app.__SLUG__.mobile',
        ),
        PolylineLayer(
          polylines: [
            for (final path in paths)
              Polyline(
                points: path.points,
                color: path.color,
                strokeWidth: path.width,
              ),
          ],
        ),
        PolygonLayer(
          polygons: [
            for (final polygon in polygons)
              if (polygon is MapVertexPolygonData)
                Polygon(
                  points: polygon.positions,
                  color: polygon.fillColor,
                  borderColor: polygon.color,
                  borderStrokeWidth: 2,
                ),
          ],
        ),
        CircleLayer(
          circles: [
            for (final polygon in polygons)
              if (polygon is MapCirclePolygonData)
                CircleMarker(
                  point: polygon.center,
                  radius: distanceToMeters(polygon.radius, polygon.unit),
                  useRadiusInMeter: true,
                  color: polygon.fillColor,
                  borderColor: polygon.color,
                  borderStrokeWidth: 2,
                ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (final marker in markers)
              Marker(
                point: marker.position,
                child: Icon(
                  Icons.location_on,
                  color: AppPalette.navy[500],
                  size: 40,
                ),
              ),
            for (final polygon in polygons)
              if (polygon is MapCirclePolygonData && polygon.showCenterMarker)
                Marker(
                  point: polygon.center,
                  child: Icon(
                    Icons.location_on,
                    color: AppPalette.navy[500],
                    size: 40,
                  ),
                ),
          ],
        ),
      ],
    );

    if (height == null) return map;
    return SizedBox(height: height, width: double.infinity, child: map);
  }
}
