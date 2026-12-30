import '../../i18n/TranslationsProvider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../palette.dart';
import 'AppMap.dart';

/// The current markers, paths, and polygons on an [EditableAppMap], reported
/// after every add/remove.
class EditableAppMapValue {
  final List<MapMarkerData> markers;
  final List<MapPathData> paths;
  final List<MapPolygonData> polygons;

  const EditableAppMapValue({
    required this.markers,
    required this.paths,
    required this.polygons,
  });
}

/// The kinds of shapes an [EditableAppMap] can be restricted to drawing via
/// its [EditableAppMap.allow] list. Defaults to all four when omitted.
enum EditableMapShapeType { marker, path, polygon, circle }

enum _DrawMode { none, marker, path, polygon, circle }

enum _ShapeKind { marker, path, polygon }

const _defaultColor = Color(0xFF3C5E8E);
const _highlightColor = Color(0xFFEA580C);

const _defaultIcon = Icon(Icons.location_on, color: _defaultColor, size: 40);
const _selectedIcon = Icon(Icons.location_on, color: _highlightColor, size: 44);

/// A draggable/drawable extension of [AppMap]: tap the toolbar to add
/// markers, paths, polygons, or circles by tapping the map, drag existing
/// markers to reposition them, and tap any shape to select (highlight) it —
/// a garbage-can button then appears in the toolbar to delete the selection.
/// Fires [onChange] with the full current state after every edit.
class EditableAppMap extends StatefulWidget {
  final List<MapMarkerData> markers;
  final List<MapPathData> paths;
  final List<MapPolygonData> polygons;
  final List<EditableMapShapeType> allow;
  final ValueChanged<EditableAppMapValue>? onChange;
  final LatLng? center;
  final double? zoom;
  final double? height;

  static const List<EditableMapShapeType> allShapeTypes =
      EditableMapShapeType.values;

  const EditableAppMap({
    super.key,
    this.markers = const [],
    this.paths = const [],
    this.polygons = const [],
    this.allow = allShapeTypes,
    this.onChange,
    this.center,
    this.zoom,
    this.height,
  });

  @override
  State<EditableAppMap> createState() => _EditableAppMapState();
}

class _EditableAppMapState extends State<EditableAppMap> {
  final MapController _controller = MapController();
  final Distance _distance = const Distance();
  final LayerHitNotifier<Object> _hitNotifier = ValueNotifier(null);
  int _nextId = 1;

  late List<MapMarkerData> _markers = List.of(widget.markers);
  late List<MapPathData> _paths = List.of(widget.paths);
  late List<MapPolygonData> _polygons = List.of(widget.polygons);

  _DrawMode _mode = _DrawMode.none;
  final List<LatLng> _draftPoints = [];
  LatLng? _draftCircleCenter;

  Object? _selectedId;
  _ShapeKind? _selectedKind;

  Object _generateId() =>
      'drawn-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';

  void _emitChange() {
    widget.onChange?.call(
      EditableAppMapValue(
        markers: _markers,
        paths: _paths,
        polygons: _polygons,
      ),
    );
  }

  void _setMode(_DrawMode mode) {
    setState(() {
      _mode = _mode == mode ? _DrawMode.none : mode;
      _draftPoints.clear();
      _draftCircleCenter = null;
      _selectedId = null;
      _selectedKind = null;
    });
  }

  void _selectShape(_ShapeKind kind, Object id) {
    setState(() {
      _selectedKind = kind;
      _selectedId = id;
    });
  }

  void _clearSelection() {
    if (_selectedId == null) return;
    setState(() {
      _selectedId = null;
      _selectedKind = null;
    });
  }

  void _deleteSelected() {
    final id = _selectedId;
    final kind = _selectedKind;
    if (id == null || kind == null) return;
    setState(() {
      switch (kind) {
        case _ShapeKind.marker:
          _markers = _markers.where((m) => m.id != id).toList();
        case _ShapeKind.path:
          _paths = _paths.where((p) => p.id != id).toList();
        case _ShapeKind.polygon:
          _polygons = _polygons.where((p) => p.id != id).toList();
      }
      _selectedId = null;
      _selectedKind = null;
    });
    _emitChange();
  }

  void _handleTap(TapPosition _, LatLng point) {
    switch (_mode) {
      case _DrawMode.none:
        final hit = _hitNotifier.value;
        if (hit == null || hit.hitValues.isEmpty) {
          _clearSelection();
          return;
        }
        final target = hit.hitValues.first as (_ShapeKind, Object);
        _selectShape(target.$1, target.$2);
      case _DrawMode.marker:
        setState(
          () => _markers = [
            ..._markers,
            MapMarkerData(id: _generateId(), position: point),
          ],
        );
        _emitChange();
      case _DrawMode.path:
      case _DrawMode.polygon:
        setState(() => _draftPoints.add(point));
      case _DrawMode.circle:
        if (_draftCircleCenter == null) {
          setState(() => _draftCircleCenter = point);
        } else {
          final radiusMeters = _distance.as(
            LengthUnit.Meter,
            _draftCircleCenter!,
            point,
          );
          setState(() {
            _polygons = [
              ..._polygons,
              MapCirclePolygonData(
                id: _generateId(),
                center: _draftCircleCenter!,
                radius: radiusMeters,
                unit: MapDistanceUnit.m,
              ),
            ];
            _draftCircleCenter = null;
            _mode = _DrawMode.none;
          });
          _emitChange();
        }
    }
  }

  void _finishDraft() {
    setState(() {
      if (_mode == _DrawMode.path && _draftPoints.length >= 2) {
        _paths = [
          ..._paths,
          MapPathData(id: _generateId(), points: List.of(_draftPoints)),
        ];
      } else if (_mode == _DrawMode.polygon && _draftPoints.length >= 3) {
        _polygons = [
          ..._polygons,
          MapVertexPolygonData(
            id: _generateId(),
            positions: List.of(_draftPoints),
          ),
        ];
      }
      _draftPoints.clear();
      _mode = _DrawMode.none;
    });
    _emitChange();
  }

  void _undoDraftPoint() {
    if (_draftPoints.isEmpty) return;
    setState(() => _draftPoints.removeLast());
  }

  void _dragMarker(MapMarkerData marker, DragUpdateDetails details) {
    final camera = _controller.camera;
    final currentOffset = camera.latLngToScreenOffset(marker.position);
    final nextLatLng = camera.screenOffsetToLatLng(
      currentOffset + details.delta,
    );
    setState(() {
      _markers = [
        for (final m in _markers)
          if (m.id == marker.id)
            MapMarkerData(id: m.id, position: nextLatLng, label: m.label)
          else
            m,
      ];
    });
  }

  Widget _draggableMarkerIcon(MapMarkerData marker) {
    final isSelected =
        _selectedKind == _ShapeKind.marker && _selectedId == marker.id;
    return GestureDetector(
      onTap: _mode == _DrawMode.none
          ? () => _selectShape(_ShapeKind.marker, marker.id)
          : null,
      onPanUpdate: (details) => _dragMarker(marker, details),
      onPanEnd: (_) => _emitChange(),
      child: isSelected ? _selectedIcon : _defaultIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final draftPathPoints =
        _mode == _DrawMode.path || _mode == _DrawMode.polygon
        ? _draftPoints
        : const <LatLng>[];

    final map = Column(
      children: [
        _Toolbar(
          allow: widget.allow,
          mode: _mode,
          hasDraft: _draftPoints.isNotEmpty,
          hasSelection: _selectedId != null,
          onSelect: _setMode,
          onFinish: _finishDraft,
          onUndo: _undoDraftPoint,
          onDelete: _deleteSelected,
        ),
        Expanded(
          child: FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: widget.center ?? const LatLng(0, 0),
              initialZoom: widget.zoom ?? (widget.center == null ? 2 : 13),
              onTap: _handleTap,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.__SLUG__.mobile',
              ),
              PolylineLayer(
                hitNotifier: _hitNotifier,
                polylines: [
                  for (final path in _paths)
                    Polyline(
                      points: path.points,
                      color:
                          _selectedKind == _ShapeKind.path &&
                              _selectedId == path.id
                          ? _highlightColor
                          : path.color,
                      strokeWidth: path.width,
                      hitValue: (_ShapeKind.path, path.id),
                    ),
                  if (draftPathPoints.length > 1)
                    Polyline(
                      points: draftPathPoints,
                      color: AppPalette.navy[500]!.withValues(alpha: 0.6),
                      strokeWidth: 3,
                      pattern: StrokePattern.dashed(segments: const [8, 6]),
                    ),
                ],
              ),
              PolygonLayer(
                hitNotifier: _hitNotifier,
                polygons: [
                  for (final polygon in _polygons)
                    if (polygon is MapVertexPolygonData)
                      Polygon(
                        points: polygon.positions,
                        color:
                            _selectedKind == _ShapeKind.polygon &&
                                _selectedId == polygon.id
                            ? _highlightColor.withValues(alpha: 0.3)
                            : polygon.fillColor,
                        borderColor:
                            _selectedKind == _ShapeKind.polygon &&
                                _selectedId == polygon.id
                            ? _highlightColor
                            : polygon.color,
                        borderStrokeWidth: 2,
                        hitValue: (_ShapeKind.polygon, polygon.id),
                      ),
                  if (_mode == _DrawMode.polygon && draftPathPoints.length > 2)
                    Polygon(
                      points: draftPathPoints,
                      color: AppPalette.navy[500]!.withValues(alpha: 0.15),
                      borderColor: AppPalette.navy[500]!.withValues(alpha: 0.6),
                      borderStrokeWidth: 2,
                    ),
                ],
              ),
              CircleLayer(
                hitNotifier: _hitNotifier,
                circles: [
                  for (final polygon in _polygons)
                    if (polygon is MapCirclePolygonData)
                      CircleMarker(
                        point: polygon.center,
                        radius: distanceToMeters(polygon.radius, polygon.unit),
                        useRadiusInMeter: true,
                        color:
                            _selectedKind == _ShapeKind.polygon &&
                                _selectedId == polygon.id
                            ? _highlightColor.withValues(alpha: 0.3)
                            : polygon.fillColor,
                        borderColor:
                            _selectedKind == _ShapeKind.polygon &&
                                _selectedId == polygon.id
                            ? _highlightColor
                            : polygon.color,
                        borderStrokeWidth: 2,
                        hitValue: (_ShapeKind.polygon, polygon.id),
                      ),
                  if (_draftCircleCenter != null)
                    CircleMarker(
                      point: _draftCircleCenter!,
                      radius: 6,
                      color: AppPalette.navy[500]!,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final marker in _markers)
                    Marker(
                      point: marker.position,
                      child: _draggableMarkerIcon(marker),
                    ),
                  for (final point in draftPathPoints)
                    Marker(
                      point: point,
                      width: 12,
                      height: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppPalette.navy[500],
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    if (widget.height == null) return map;
    return SizedBox(height: widget.height, width: double.infinity, child: map);
  }
}

class _Toolbar extends StatelessWidget {
  final List<EditableMapShapeType> allow;
  final _DrawMode mode;
  final bool hasDraft;
  final bool hasSelection;
  final ValueChanged<_DrawMode> onSelect;
  final VoidCallback onFinish;
  final VoidCallback onUndo;
  final VoidCallback onDelete;

  const _Toolbar({
    required this.allow,
    required this.mode,
    required this.hasDraft,
    required this.hasSelection,
    required this.onSelect,
    required this.onFinish,
    required this.onUndo,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final showFinish =
        (mode == _DrawMode.path || mode == _DrawMode.polygon) && hasDraft;

    return Material(
      elevation: 1,
      child: Row(
        children: [
          if (allow.contains(EditableMapShapeType.marker))
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.addMarker', null),
              icon: const Icon(Icons.location_on),
              isSelected: mode == _DrawMode.marker,
              onPressed: () => onSelect(_DrawMode.marker),
            ),
          if (allow.contains(EditableMapShapeType.path))
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.drawPath', null),
              icon: const Icon(Icons.timeline),
              isSelected: mode == _DrawMode.path,
              onPressed: () => onSelect(_DrawMode.path),
            ),
          if (allow.contains(EditableMapShapeType.polygon))
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.drawPolygon', null),
              icon: const Icon(Icons.pentagon_outlined),
              isSelected: mode == _DrawMode.polygon,
              onPressed: () => onSelect(_DrawMode.polygon),
            ),
          if (allow.contains(EditableMapShapeType.circle))
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.drawCircle', null),
              icon: const Icon(Icons.circle_outlined),
              isSelected: mode == _DrawMode.circle,
              onPressed: () => onSelect(_DrawMode.circle),
            ),
          const Spacer(),
          if (hasSelection)
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.deleteSelected', null),
              icon: const Icon(Icons.delete_outline, color: _highlightColor),
              onPressed: onDelete,
            ),
          if (hasDraft)
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.undoLastPoint', null),
              icon: const Icon(Icons.undo),
              onPressed: onUndo,
            ),
          if (showFinish)
            IconButton(
              tooltip: Translations.of(context).translate('map.editor.finishShape', null),
              icon: const Icon(Icons.check),
              onPressed: onFinish,
            ),
        ],
      ),
    );
  }
}
