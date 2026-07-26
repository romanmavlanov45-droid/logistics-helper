import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/locale_provider.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/cargo/cargo_provider.dart';
import '../../features/ai/chat_provider.dart';

export 'map_providers.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final localeNotifierProvider = ChangeNotifierProvider<LocaleProvider>((ref) {
  return LocaleProvider(ref.watch(sharedPreferencesProvider));
});

final authNotifierProvider = ChangeNotifierProvider<AuthProvider>((ref) {
  return AuthProvider();
});

final cargoNotifierProvider = ChangeNotifierProvider<CargoProvider>((ref) {
  return CargoProvider();
});

final chatNotifierProvider = ChangeNotifierProvider<ChatProvider>((ref) {
  return ChatProvider();
});
