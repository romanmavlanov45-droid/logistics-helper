/// Предпочтение пользователя (настройки).
enum MapEnginePreference {
  maplibre,
  flutterMap,
  auto;

  static MapEnginePreference fromString(String? raw) {
    switch (raw) {
      case 'flutter_map':
        return MapEnginePreference.flutterMap;
      case 'auto':
        return MapEnginePreference.auto;
      case 'maplibre':
      default:
        return MapEnginePreference.maplibre;
    }
  }

  String get storageValue {
    switch (this) {
      case MapEnginePreference.maplibre:
        return 'maplibre';
      case MapEnginePreference.flutterMap:
        return 'flutter_map';
      case MapEnginePreference.auto:
        return 'auto';
    }
  }
}

/// Фактически используемый движок карты.
enum MapEngine {
  maplibre,
  flutterMap,
}
