import 'package:flutter/material.dart';

import 'app_localizations.dart';
import 'arb/app_ru.arb.dart';
import 'arb/app_kk.arb.dart';
import 'arb/app_ky.arb.dart';
import 'arb/app_uz.arb.dart';
import 'arb/app_tg.arb.dart';
import 'arb/app_ka.arb.dart';

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
