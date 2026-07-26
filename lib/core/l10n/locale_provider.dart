import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._prefs) {
    final code = _prefs.getString(_key) ?? AppConfig.defaultLanguageCode;
    _locale = Locale(code);
  }

  static const _key = 'app_locale';

  final SharedPreferences _prefs;
  late Locale _locale;

  Locale get locale => _locale;

  void setLocale(String languageCode) {
    if (!AppConfig.supportedLanguageCodes.contains(languageCode)) return;
    _locale = Locale(languageCode);
    _prefs.setString(_key, languageCode);
    notifyListeners();
  }
}
