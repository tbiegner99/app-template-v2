import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:__SLUG__/components/elements/containers/AppMap.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

// No `height` is set on any AppMap below — that's the default: it expands to
// fill whatever space its parent gives it. Scaffold gives its body the full
// remaining screen area, so that's the wrapper used here to demonstrate it
// (use `Expanded`/`SizedBox.expand` instead if you're already inside a
// Column/Row).

@widgetbook.UseCase(name: 'Empty', type: AppMap)
Widget mapEmpty(BuildContext context) {
  return const Scaffold(body: AppMap());
}

@widgetbook.UseCase(name: 'With markers', type: AppMap)
Widget mapWithMarkers(BuildContext context) {
  return const Scaffold(
    body: AppMap(
      markers: [
        MapMarkerData(
          id: 1,
          position: LatLng(40.7128, -74.006),
          label: Text('New York'),
        ),
        MapMarkerData(
          id: 2,
          position: LatLng(34.0522, -118.2437),
          label: Text('Los Angeles'),
        ),
        MapMarkerData(
          id: 3,
          position: LatLng(41.8781, -87.6298),
          label: Text('Chicago'),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'With paths', type: AppMap)
Widget mapWithPaths(BuildContext context) {
  return const Scaffold(
    body: AppMap(
      paths: [
        MapPathData(
          id: 'east-coast',
          points: [
            LatLng(40.7128, -74.006),
            LatLng(39.9526, -75.1652),
            LatLng(38.9072, -77.0369),
            LatLng(37.5407, -77.436),
          ],
        ),
        MapPathData(
          id: 'west-coast',
          color: Color(0xFFC2410C),
          points: [
            LatLng(47.6062, -122.3321),
            LatLng(45.5152, -122.6784),
            LatLng(37.7749, -122.4194),
            LatLng(34.0522, -118.2437),
          ],
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'With polygons', type: AppMap)
Widget mapWithPolygons(BuildContext context) {
  return const Scaffold(
    body: AppMap(
      polygons: [
        MapVertexPolygonData(
          id: 'manhattan',
          label: Text('Manhattan (approx.)'),
          positions: [
            LatLng(40.7791, -73.9707),
            LatLng(40.7484, -74.0084),
            LatLng(40.7014, -74.0154),
            LatLng(40.7003, -73.9721),
            LatLng(40.7484, -73.9327),
          ],
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'With circles', type: AppMap)
Widget mapWithCircles(BuildContext context) {
  return const Scaffold(
    body: AppMap(
      polygons: [
        MapCirclePolygonData(
          id: 'downtown',
          label: Text('1 mile radius (default unit)'),
          center: LatLng(40.7484, -73.9857),
          radius: 1,
        ),
        MapCirclePolygonData(
          id: 'zone-2',
          label: Text('500m radius'),
          center: LatLng(40.73, -73.935),
          radius: 500,
          unit: MapDistanceUnit.m,
          color: Color(0xFFC2410C),
          fillColor: Color(0x33C2410C),
          showCenterMarker: true,
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Markers, paths, and polygons', type: AppMap)
Widget mapCombined(BuildContext context) {
  return const Scaffold(
    body: AppMap(
      markers: [
        MapMarkerData(
          id: 1,
          position: LatLng(40.7484, -73.9857),
          label: Text('Empire State Building'),
        ),
        MapMarkerData(
          id: 2,
          position: LatLng(40.7061, -73.9969),
          label: Text('Brooklyn Bridge'),
        ),
      ],
      paths: [
        MapPathData(
          id: 'walk',
          points: [LatLng(40.7484, -73.9857), LatLng(40.7061, -73.9969)],
        ),
      ],
      polygons: [
        MapVertexPolygonData(
          id: 'manhattan',
          label: Text('Manhattan (approx.)'),
          positions: [
            LatLng(40.7791, -73.9707),
            LatLng(40.7484, -74.0084),
            LatLng(40.7014, -74.0154),
            LatLng(40.7003, -73.9721),
            LatLng(40.7484, -73.9327),
          ],
        ),
        MapCirclePolygonData(
          id: 'zone-2',
          label: Text('500m radius'),
          center: LatLng(40.73, -73.935),
          radius: 500,
          unit: MapDistanceUnit.m,
          color: Color(0xFFC2410C),
          fillColor: Color(0x33C2410C),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Fixed height', type: AppMap)
Widget mapFixedHeight(BuildContext context) {
  return const AppMap(
    height: 400,
    markers: [
      MapMarkerData(
        id: 1,
        position: LatLng(40.7484, -73.9857),
        label: Text('New York'),
      ),
    ],
  );
}
