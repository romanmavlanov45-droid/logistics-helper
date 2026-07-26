import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Конфигурация API.
/// Приоритет: `--dart-define=API_BASE_URL` → файл окружения
/// (`.env` или `.env.production` при `APP_ENV=production`) → fallback.
class AppConfig {
  AppConfig._();

  static const String apiBaseUrlFromDefine = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get apiBaseUrl {
    final fromDefine = apiBaseUrlFromDefine.trim();
    if (fromDefine.isNotEmpty) {
      return _normalizeApiBaseUrl(fromDefine);
    }
    final fromEnv = dotenv.env['API_BASE_URL']?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) {
      return _normalizeApiBaseUrl(fromEnv);
    }
    return _normalizeApiBaseUrl('http://10.0.2.2:3000');
  }

  static String _normalizeApiBaseUrl(String url) {
    var normalized = url.replaceAll(RegExp(r'/+$'), '');
    if (!normalized.endsWith('/api/v1')) {
      normalized = '$normalized/api/v1';
    }
    return normalized;
  }

  static const supportedLanguageCodes = ['ru', 'kk', 'ky', 'uz', 'tg', 'ka'];

  static const defaultLanguageCode = 'ru';

  static const String maplibreStyleUrl =
      'https://demotiles.maplibre.org/style.json';

  static const String flutterMapTileUrl =
      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const List<String> flutterMapTileSubdomains = ['a', 'b', 'c'];

  static const String flutterMapUserAgent = 'com.logistics.mobile';
}
