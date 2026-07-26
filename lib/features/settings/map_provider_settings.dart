import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/maps/map_engine_type.dart';
import '../../core/services/map_provider_service.dart';
import '../../core/services/offline_maps_service.dart';
import '../../providers/map_provider_factory.dart';
import '../../providers/map_provider_selector.dart';

/// Устаревший ChangeNotifier. Используйте Riverpod:
/// [mapEnginePreferenceProvider], [mapProviderSelectorProvider].
@Deprecated('Use mapEnginePreferenceProvider from core/providers/map_providers.dart')
class MapProviderSettings extends ChangeNotifier {
  MapProviderSettings(SharedPreferences prefs)
      : _service = MapProviderService(prefs),
        _offlineMapsService = OfflineMapsService(prefs) {
    _factory = MapProviderFactory(
      offlineMapsService: _offlineMapsService,
      mapProviderService: _service,
    );
  }

  final MapProviderService _service;
  final OfflineMapsService _offlineMapsService;
  late final MapProviderFactory _factory;

  MapEnginePreference get preference => _service.readPreference();

  MapEnginePreference get displayPreference =>
      preference == MapEnginePreference.flutterMap
          ? MapEnginePreference.flutterMap
          : MapEnginePreference.maplibre;

  MapProviderSelector get selector => MapProviderSelector(
        mapProviderService: _service,
        offlineMapsService: _offlineMapsService,
        mapProviderFactory: _factory,
      );

  Future<void> setPreference(MapEnginePreference value) async {
    await _service.setPreference(value);
    notifyListeners();
  }
}
