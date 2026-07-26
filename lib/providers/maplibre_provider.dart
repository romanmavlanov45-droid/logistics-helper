import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;

import '../core/config/app_config.dart';
import '../core/services/offline_maps_service.dart';
import 'map_provider.dart';

class MapLibreProvider extends MapProvider {
  MapLibreProvider({
    this.myLocationEnabled = false,
    this.offlineMapsService,
  });

  final bool myLocationEnabled;
  final OfflineMapsService? offlineMapsService;

  final List<MapMarker> _markers = [];
  final List<MapRoute> _routes = [];
  _MapLibreProviderHostState? _host;

  void _attach(_MapLibreProviderHostState host) => _host = host;

  void _detach(_MapLibreProviderHostState host) {
    if (_host == host) _host = null;
  }

  void _refresh() => _host?._rebuild();

  List<MapMarker> _allMarkers(List<MapMarker> initial) => [
        ...initial,
        ..._markers,
      ];

  List<MapRoute> _allRoutes(List<MapRoute> initial) => [
        ...initial,
        ..._routes,
      ];

  @override
  Future<void> addMarker(LatLng point, String label) async {
    _markers.add(MapMarker(point: point, label: label));
    _refresh();
  }

  @override
  Future<void> addRoute(
    List<LatLng> points, {
    Color color = const Color(0xFF1E3A5F),
  }) async {
    _routes.add(MapRoute(points: points, color: color));
    _refresh();
  }

  @override
  Future<void> centerOn(LatLng point, {double? zoom}) async {
    await _host?._centerOn(point, zoom: zoom);
  }

  @override
  Widget buildMap({
    required BuildContext context,
    required List<MapMarker> markers,
    required List<MapRoute> routes,
    required LatLng? initialCenter,
    required double initialZoom,
    required void Function(LatLng point) onTap,
    required void Function(LatLng point) onLongPress,
  }) {
    return _MapLibreProviderHost(
      provider: this,
      initialMarkers: markers,
      initialRoutes: routes,
      initialCenter: initialCenter ?? const LatLng(55.7558, 37.6173),
      initialZoom: initialZoom,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }

  static String colorToHex(Color color) {
    final r = (color.r * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#$r$g$b';
  }
}

class _MapLibreProviderHost extends StatefulWidget {
  const _MapLibreProviderHost({
    required this.provider,
    required this.initialMarkers,
    required this.initialRoutes,
    required this.initialCenter,
    required this.initialZoom,
    required this.onTap,
    required this.onLongPress,
  });

  final MapLibreProvider provider;
  final List<MapMarker> initialMarkers;
  final List<MapRoute> initialRoutes;
  final LatLng initialCenter;
  final double initialZoom;
  final void Function(LatLng point) onTap;
  final void Function(LatLng point) onLongPress;

  @override
  State<_MapLibreProviderHost> createState() => _MapLibreProviderHostState();
}

class _MapLibreProviderHostState extends State<_MapLibreProviderHost> {
  ml.MapLibreMapController? _controller;
  final List<ml.Line> _lines = [];
  final List<ml.Symbol> _symbols = [];
  int _generation = 0;
  String? _styleString;
  bool _styleLoading = true;

  @override
  void initState() {
    super.initState();
    widget.provider._attach(this);
    _loadStyle();
  }

  Future<void> _loadStyle() async {
    final offline = widget.provider.offlineMapsService;
    final style = offline == null
        ? AppConfig.maplibreStyleUrl
        : await offline.resolveMapStyle(
            onlineStyleUrl: AppConfig.maplibreStyleUrl,
          );

    if (!mounted) return;
    setState(() {
      _styleString = style;
      _styleLoading = false;
    });
  }

  @override
  void dispose() {
    widget.provider._detach(this);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() => _generation++);
    _syncAnnotations();
  }

  Future<void> _centerOn(LatLng point, {double? zoom}) async {
    final controller = _controller;
    if (controller == null) return;
    await controller.animateCamera(
      ml.CameraUpdate.newLatLngZoom(
        ml.LatLng(point.latitude, point.longitude),
        zoom ?? widget.initialZoom,
      ),
    );
  }

  Future<void> _onCreated(ml.MapLibreMapController controller) async {
    _controller = controller;
    await _syncAnnotations();
  }

  Future<void> _syncAnnotations() async {
    final controller = _controller;
    if (controller == null) return;

    for (final line in _lines) {
      await controller.removeLine(line);
    }
    _lines.clear();

    for (final symbol in _symbols) {
      await controller.removeSymbol(symbol);
    }
    _symbols.clear();

    final routes = widget.provider._allRoutes(widget.initialRoutes);
    for (final route in routes) {
      if (route.points.length < 2) continue;
      final line = await controller.addLine(
        ml.LineOptions(
          geometry: route.points
              .map((p) => ml.LatLng(p.latitude, p.longitude))
              .toList(),
          lineColor: MapLibreProvider.colorToHex(route.color),
          lineWidth: route.strokeWidth,
        ),
      );
      _lines.add(line);
    }

    final markers = widget.provider._allMarkers(widget.initialMarkers);
    for (final marker in markers) {
      final symbol = await controller.addSymbol(
        ml.SymbolOptions(
          geometry: ml.LatLng(marker.point.latitude, marker.point.longitude),
          textField: marker.label.isEmpty ? '●' : marker.label,
          textSize: marker.label.isEmpty ? 16 : 12,
          textColor: MapLibreProvider.colorToHex(marker.color),
        ),
      );
      _symbols.add(symbol);
    }
  }

  @override
  void didUpdateWidget(_MapLibreProviderHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMarkers != widget.initialMarkers ||
        oldWidget.initialRoutes != widget.initialRoutes) {
      _syncAnnotations();
    }
  }

  @override
  Widget build(BuildContext context) {
    final _ = _generation;

    if (_styleLoading || _styleString == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return ml.MapLibreMap(
      styleString: _styleString!,
      initialCameraPosition: ml.CameraPosition(
        target: ml.LatLng(
          widget.initialCenter.latitude,
          widget.initialCenter.longitude,
        ),
        zoom: widget.initialZoom,
      ),
      myLocationEnabled: widget.provider.myLocationEnabled,
      onMapCreated: _onCreated,
    );
  }
}
