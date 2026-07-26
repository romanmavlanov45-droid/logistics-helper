import '../core/maps/map_engine_type.dart';
import '../core/services/map_provider_service.dart';
import '../core/services/offline_maps_service.dart';
import 'flutter_map_provider.dart';
import 'map_provider.dart';
import 'maplibre_provider.dart';

/// Фабрика [MapProvider] с внедрёнными зависимостями.
class MapProviderFactory {
  const MapProviderFactory({
    required OfflineMapsService offlineMapsService,
    required MapProviderService mapProviderService,
  })  : _offlineMapsService = offlineMapsService,
        _mapProviderService = mapProviderService;

  final OfflineMapsService _offlineMapsService;
  final MapProviderService _mapProviderService;

  MapProvider create(
    MapEngine engine, {
    bool myLocationEnabled = false,
  }) {
    switch (engine) {
      case MapEngine.maplibre:
        return MapLibreProvider(
          myLocationEnabled: myLocationEnabled,
          offlineMapsService: _offlineMapsService,
        );
      case MapEngine.flutterMap:
        return FlutterMapProvider(
          offlineMapsService: _offlineMapsService,
          mapProviderService: _mapProviderService,
        );
    }
  }
}
