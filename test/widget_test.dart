import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logistics_assistant/core/l10n/app_localizations.dart';

void main() {
  test('Russian localization has app title', () {
    final l10n = AppLocalizations(const Locale('ru'));
    expect(l10n.appTitle, 'Логистический помощник');
  });

  test('Kazakh localization has app title', () {
    final l10n = AppLocalizations(const Locale('kk'));
    expect(l10n.appTitle, 'Логистикалық көмекші');
  });
}
