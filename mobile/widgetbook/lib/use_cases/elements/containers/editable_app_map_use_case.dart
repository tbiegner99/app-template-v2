import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:__SLUG__/components/elements/containers/AppMap.dart';
import 'package:__SLUG__/components/elements/containers/EditableAppMap.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Empty', type: EditableAppMap)
Widget editableMapEmpty(BuildContext context) {
  return Scaffold(
    body: EditableAppMap(
      center: const LatLng(40.7484, -73.9857),
      zoom: 13,
      onChange: (value) {
        debugPrint(
          'markers: ${value.markers.length}, paths: ${value.paths.length}, '
          'polygons: ${value.polygons.length}',
        );
      },
    ),
  );
}

@widgetbook.UseCase(name: 'Markers only', type: EditableAppMap)
Widget editableMapMarkersOnly(BuildContext context) {
  return Scaffold(
    body: EditableAppMap(
      center: const LatLng(40.7484, -73.9857),
      zoom: 13,
      allow: const [EditableMapShapeType.marker],
    ),
  );
}

@widgetbook.UseCase(name: 'With initial shapes', type: EditableAppMap)
Widget editableMapWithInitialShapes(BuildContext context) {
  return Scaffold(
    body: EditableAppMap(
      center: const LatLng(40.7484, -73.9857),
      zoom: 13,
      markers: const [
        MapMarkerData(
          id: 1,
          position: LatLng(40.7484, -73.9857),
          label: Text('Start'),
        ),
      ],
      paths: const [
        MapPathData(
          id: 'walk',
          points: [LatLng(40.7484, -73.9857), LatLng(40.7061, -73.9969)],
        ),
      ],
      polygons: const [
        MapCirclePolygonData(
          id: 'zone',
          center: LatLng(40.73, -73.935),
          radius: 500,
          unit: MapDistanceUnit.m,
        ),
      ],
    ),
  );
}
