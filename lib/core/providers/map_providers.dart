import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/map_provider_factory.dart';
import '../../providers/map_provider_selector.dart';
import '../maps/map_engine_type.dart';
import '../services/map_provider_service.dart';
import '../services/offline_maps_service.dart';
import 'app_providers.dart' show sharedPreferencesProvider;

final offlineMapsServiceProvider = Provider<OfflineMapsService>((ref) {
  return OfflineMapsService(ref.watch(sharedPreferencesProvider));
});

final mapProviderServiceProvider = Provider<MapProviderService>((ref) {
  return MapProviderService(ref.watch(sharedPreferencesProvider));
});

final mapProviderFactoryProvider = Provider<MapProviderFactory>((ref) {
  return MapProviderFactory(
    offlineMapsService: ref.watch(offlineMapsServiceProvider),
    mapProviderService: ref.watch(mapProviderServiceProvider),
  );
});

final mapProviderSelectorProvider = Provider<MapProviderSelector>((ref) {
  return MapProviderSelector(
    mapProviderService: ref.watch(mapProviderServiceProvider),
    offlineMapsService: ref.watch(offlineMapsServiceProvider),
    mapProviderFactory: ref.watch(mapProviderFactoryProvider),
  );
});

/// Предпочтение движка карты (SharedPreferences + реактивное состояние).
class MapEnginePreferenceNotifier extends Notifier<MapEnginePreference> {
  @override
  MapEnginePreference build() {
    return ref.watch(mapProviderServiceProvider).readPreference();
  }

  Future<void> updatePreference(MapEnginePreference preference) async {
    await ref.read(mapProviderServiceProvider).setPreference(preference);
    state = preference;
  }

  MapEnginePreference get displayPreference =>
      state == MapEnginePreference.flutterMap
          ? MapEnginePreference.flutterMap
          : MapEnginePreference.maplibre;
}

final mapEnginePreferenceProvider =
    NotifierProvider<MapEnginePreferenceNotifier, MapEnginePreference>(
  MapEnginePreferenceNotifier.new,
);
