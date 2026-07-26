import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/maps/map_engine_type.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/map_providers.dart';
import '../../core/routes/app_routes.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;

  static const _mapTypeOptions = [
    MapEnginePreference.maplibre,
    MapEnginePreference.flutterMap,
  ];

  static const _languageNames = {
    'ru': 'Русский',
    'kk': 'Қазақша',
    'ky': 'Кыргызча',
    'uz': 'Oʻzbekcha',
    'tg': 'Тоҷикӣ',
    'ka': 'ქართული',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final response = await ApiClient.instance.get('/users/settings');
      final data = response.data as Map<String, dynamic>?;
      if (data != null && mounted) {
        setState(() {
          _notificationsEnabled =
              data['notificationsEnabled'] as bool? ?? true;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    try {
      await ApiClient.instance.patch('/users/settings', data: {
        'notificationsEnabled': value,
      });
    } catch (_) {}
  }

  Future<void> _logout() async {
    await ref.read(authNotifierProvider).logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  String _mapTypeLabel(AppLocalizations l10n, MapEnginePreference preference) {
    switch (preference) {
      case MapEnginePreference.maplibre:
      case MapEnginePreference.auto:
        return l10n.settingsMapTypeMaplibre;
      case MapEnginePreference.flutterMap:
        return l10n.settingsMapTypeOsm;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = ref.watch(localeNotifierProvider);
    ref.watch(mapEnginePreferenceProvider);
    final groupValue =
        ref.read(mapEnginePreferenceProvider.notifier).displayPreference;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.language),
            subtitle: Text(
              _languageNames[localeProvider.locale.languageCode] ?? 'Русский',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguagePicker(context),
          ),
          SwitchListTile(
            title: Text(l10n.notifications),
            value: _notificationsEnabled,
            onChanged: _saveNotifications,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.settingsMapType,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ..._mapTypeOptions.map(
            (pref) => RadioListTile<MapEnginePreference>(
              title: Text(_mapTypeLabel(l10n, pref)),
              value: pref,
              groupValue: groupValue,
              onChanged: (value) async {
                if (value == null) return;
                await ref
                    .read(mapEnginePreferenceProvider.notifier)
                    .updatePreference(value);
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(l10n.logout, style: const TextStyle(color: Colors.red)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = ref.read(localeNotifierProvider);

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.language, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            ...AppConfig.supportedLanguageCodes.map((code) {
              return RadioListTile<String>(
                title: Text(_languageNames[code] ?? code),
                value: code,
                groupValue: localeProvider.locale.languageCode,
                onChanged: (value) {
                  if (value != null) {
                    localeProvider.setLocale(value);
                    ApiClient.instance.patch('/users/me', data: {
                      'language': value,
                    });
                  }
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
