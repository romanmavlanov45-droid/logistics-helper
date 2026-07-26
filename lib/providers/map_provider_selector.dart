import '../core/maps/map_engine_type.dart';
import '../core/services/map_provider_service.dart';
import '../core/services/offline_maps_service.dart';
import 'map_provider.dart';
import 'map_provider_factory.dart';

class MapProviderSelection {
  const MapProviderSelection({
    required this.engine,
    required this.provider,
  });

  final MapEngine engine;
  final MapProvider provider;
}

class MapProviderSelector {
  MapProviderSelector({
    required MapProviderService mapProviderService,
    required OfflineMapsService offlineMapsService,
    required MapProviderFactory mapProviderFactory,
  })  : _mapProviderService = mapProviderService,
        _offlineMapsService = offlineMapsService,
        _mapProviderFactory = mapProviderFactory;

  final MapProviderService _mapProviderService;
  final OfflineMapsService _offlineMapsService;
  final MapProviderFactory _mapProviderFactory;

  MapEngine? lastEngine;

  Future<MapProvider> getProvider({
    bool myLocationEnabled = false,
    MapEnginePreference? preference,
  }) async {
    final selection = await resolve(
      myLocationEnabled: myLocationEnabled,
      preference: preference,
    );
    lastEngine = selection.engine;
    return selection.provider;
  }

  Future<MapProviderSelection> resolve({
    bool myLocationEnabled = false,
    MapEnginePreference? preference,
  }) async {
    final pref = preference ?? _mapProviderService.readPreference();
    final engine = await _resolveEngine(pref);
    final provider = _mapProviderFactory.create(
      engine,
      myLocationEnabled: myLocationEnabled,
    );
    return MapProviderSelection(engine: engine, provider: provider);
  }

  Future<MapEngine> _resolveEngine(MapEnginePreference preference) async {
    switch (preference) {
      case MapEnginePreference.maplibre:
        return MapEngine.maplibre;
      case MapEnginePreference.flutterMap:
        return MapEngine.flutterMap;
      case MapEnginePreference.auto:
        final online = await _mapProviderService.isOnline();
        if (!online) {
          final hasLocalTiles = await _offlineMapsService.hasOfflineTiles();
          if (hasLocalTiles) {
            return MapEngine.flutterMap;
          }
        }
        return MapEngine.maplibre;
    }
  }
}
