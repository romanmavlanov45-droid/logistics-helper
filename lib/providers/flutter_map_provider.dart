import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/config/app_config.dart';
import '../core/l10n/app_localizations.dart';
import '../core/models/offline_tile_source.dart';
import '../core/services/map_provider_service.dart';
import '../core/services/mbtiles_tile_provider.dart';
import '../core/services/offline_maps_service.dart';
import 'map_provider.dart';

class FlutterMapMarker {
  const FlutterMapMarker({required this.marker});

  final Marker marker;

  factory FlutterMapMarker.fromMapMarker(MapMarker mapMarker) {
    if (mapMarker.label.isEmpty) {
      return FlutterMapMarker(
        marker: Marker(
          point: mapMarker.point,
          width: mapMarker.radius * 2,
          height: mapMarker.radius * 2,
          child: Container(
            decoration: BoxDecoration(
              color: mapMarker.color.withOpacity(0.9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      );
    }

    return FlutterMapMarker(
      marker: Marker(
        point: mapMarker.point,
        width: 140,
        height: 48,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: mapMarker.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                mapMarker.label,
                style: const TextStyle(color: Colors.white, fontSize: 11),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlutterMapPolyline {
  const FlutterMapPolyline({required this.polyline});

  final Polyline polyline;

  factory FlutterMapPolyline.fromMapRoute(MapRoute route) {
    return FlutterMapPolyline(
      polyline: Polyline(
        points: route.points,
        color: route.color,
        strokeWidth: route.strokeWidth,
      ),
    );
  }
}

enum _FlutterTileMode {
  loading,
  online,
  offlineFile,
  offlineMbtiles,
  offlineUnavailable,
}

class FlutterMapProvider extends MapProvider {
  FlutterMapProvider({
    this.offlineMapsService,
    this.mapProviderService,
  });

  final OfflineMapsService? offlineMapsService;
  final MapProviderService? mapProviderService;

  final List<MapMarker> _markers = [];
  final List<MapRoute> _routes = [];
  _FlutterMapProviderHostState? _host;

  void _attach(_FlutterMapProviderHostState host) => _host = host;

  void _detach(_FlutterMapProviderHostState host) {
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
    _host?._centerOn(point, zoom: zoom);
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
    return _FlutterMapProviderHost(
      provider: this,
      initialMarkers: markers,
      initialRoutes: routes,
      initialCenter: initialCenter ?? const LatLng(55.7558, 37.6173),
      initialZoom: initialZoom,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class _FlutterMapProviderHost extends StatefulWidget {
  const _FlutterMapProviderHost({
    required this.provider,
    required this.initialMarkers,
    required this.initialRoutes,
    required this.initialCenter,
    required this.initialZoom,
    required this.onTap,
    required this.onLongPress,
  });

  final FlutterMapProvider provider;
  final List<MapMarker> initialMarkers;
  final List<MapRoute> initialRoutes;
  final LatLng initialCenter;
  final double initialZoom;
  final void Function(LatLng point) onTap;
  final void Function(LatLng point) onLongPress;

  @override
  State<_FlutterMapProviderHost> createState() => _FlutterMapProviderHostState();
}

class _FlutterMapProviderHostState extends State<_FlutterMapProviderHost> {
  final MapController _mapController = MapController();
  _FlutterTileMode _tileMode = _FlutterTileMode.loading;
  OfflineTileSource? _offlineSource;
  MbTilesTileProvider? _mbtilesProvider;
  int _generation = 0;
  bool _offlineNoticeShown = false;

  @override
  void initState() {
    super.initState();
    widget.provider._attach(this);
    _loadTilesSource();
  }

  @override
  void dispose() {
    _mbtilesProvider?.disposeProvider();
    widget.provider._detach(this);
    super.dispose();
  }

  Future<void> _loadTilesSource() async {
    final offline = widget.provider.offlineMapsService;
    final connectivity = widget.provider.mapProviderService;

    if (offline == null || connectivity == null) {
      if (!mounted) return;
      setState(() => _tileMode = _FlutterTileMode.online);
      return;
    }

    final online = await connectivity.isOnline();
    final source = await offline.resolveOfflineTileSource();

    if (!mounted) return;

    if (!online) {
      if (source == null) {
        setState(() => _tileMode = _FlutterTileMode.offlineUnavailable);
        _showOfflineNotice();
        return;
      }

      await _applyOfflineSource(source);
      return;
    }

    await _mbtilesProvider?.disposeProvider();
    _mbtilesProvider = null;
    setState(() {
      _offlineSource = null;
      _tileMode = _FlutterTileMode.online;
    });
  }

  Future<void> _applyOfflineSource(OfflineTileSource source) async {
    await _mbtilesProvider?.disposeProvider();
    _mbtilesProvider = null;

    if (source.kind == OfflineTileKind.mbtiles) {
      _mbtilesProvider = MbTilesTileProvider(source.path);
      setState(() {
        _offlineSource = source;
        _tileMode = _FlutterTileMode.offlineMbtiles;
      });
      return;
    }

    setState(() {
      _offlineSource = source;
      _tileMode = _FlutterTileMode.offlineFile;
    });
  }

  void _showOfflineNotice() {
    if (_offlineNoticeShown || !mounted) return;
    _offlineNoticeShown = true;
    final message = AppLocalizations.of(context).offlineNoLocalMaps;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _rebuild() {
    if (mounted) setState(() => _generation++);
  }

  void _centerOn(LatLng point, {double? zoom}) {
    _mapController.move(point, zoom ?? widget.initialZoom);
  }

  List<Marker> _buildMarkers() {
    return widget.provider
        ._allMarkers(widget.initialMarkers)
        .map(FlutterMapMarker.fromMapMarker)
        .map((item) => item.marker)
        .toList();
  }

  List<Polyline> _buildPolylines() {
    return widget.provider
        ._allRoutes(widget.initialRoutes)
        .where((route) => route.points.length >= 2)
        .map(FlutterMapPolyline.fromMapRoute)
        .map((item) => item.polyline)
        .toList();
  }

  Widget _buildTileLayer() {
    switch (_tileMode) {
      case _FlutterTileMode.offlineFile:
        final normalized = _offlineSource!.path.replaceAll('\\', '/');
        return TileLayer(
          urlTemplate: '$normalized/{z}/{x}/{y}.png',
          tileProvider: FileTileProvider(),
        );
      case _FlutterTileMode.offlineMbtiles:
        return TileLayer(
          tileProvider: _mbtilesProvider!,
        );
      case _FlutterTileMode.online:
        return TileLayer(
          urlTemplate: AppConfig.flutterMapTileUrl,
          subdomains: AppConfig.flutterMapTileSubdomains,
          userAgentPackageName: AppConfig.flutterMapUserAgent,
        );
      case _FlutterTileMode.loading:
      case _FlutterTileMode.offlineUnavailable:
        return const SizedBox.shrink();
    }
  }

  Widget _buildUnavailableOverlay() {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off, size: 48, color: Colors.grey.shade600),
          const SizedBox(height: 12),
          Text(
            l10n.offlineNoLocalMaps,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _ = _generation;

    if (_tileMode == _FlutterTileMode.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_tileMode == _FlutterTileMode.offlineUnavailable) {
      return Stack(
        children: [
          _buildUnavailableOverlay(),
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialCenter,
              initialZoom: widget.initialZoom,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.none,
              ),
            ),
            children: [
              PolylineLayer(polylines: _buildPolylines()),
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),
        ],
      );
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: widget.initialCenter,
        initialZoom: widget.initialZoom,
        onTap: (_, point) => widget.onTap(point),
        onLongPress: (_, point) => widget.onLongPress(point),
      ),
      children: [
        _buildTileLayer(),
        PolylineLayer(polylines: _buildPolylines()),
        MarkerLayer(markers: _buildMarkers()),
      ],
    );
  }
}
