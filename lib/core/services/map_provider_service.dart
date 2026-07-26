import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../maps/map_engine_type.dart';

class MapProviderService {
  MapProviderService(this._prefs);

  static const _prefKey = 'map_engine_preference';

  final SharedPreferences _prefs;

  MapEnginePreference readPreference() {
    return MapEnginePreference.fromString(_prefs.getString(_prefKey));
  }

  Future<void> setPreference(MapEnginePreference preference) async {
    await _prefs.setString(_prefKey, preference.storageValue);
  }

  Future<bool> isOnline() async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
      await dio.head(AppConfig.maplibreStyleUrl);
      return true;
    } catch (_) {
      return false;
    }
  }
}
