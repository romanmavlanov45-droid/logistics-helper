import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/app_providers.dart';
import 'core/services/fcm_service.dart';

/// APP_ENV=production → загружается `.env.production`, иначе `.env`.
/// URL API можно переопределить: `--dart-define=API_BASE_URL=https://...`
const String _appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'development');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final envFile =
      _appEnv.toLowerCase() == 'production' ? '.env.production' : '.env';
  await dotenv.load(fileName: envFile);

  final prefs = await SharedPreferences.getInstance();
  await FcmService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const LogisticsApp(),
    ),
  );
}
