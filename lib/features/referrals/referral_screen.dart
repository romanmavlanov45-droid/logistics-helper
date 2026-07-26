import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';

class ReferralScreen extends ConsumerStatefulWidget {
  const ReferralScreen({super.key});

  @override
  ConsumerState<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends ConsumerState<ReferralScreen> {
  String? _code;
  int _points = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ApiClient.instance.get('/referrals/me');
      final data = response.data as Map<String, dynamic>?;
      _code = data?['referralCode'] as String?;
      _points = (data?['referralPoints'] as num?)?.toInt() ?? 0;
    } catch (_) {
      if (mounted) {
        _code = ref.read(authNotifierProvider).user?.referralCode;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  void _copyCode() {
    if (_code == null) return;
    Clipboard.setData(ClipboardData(text: _code!));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).copyCode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.referrals)),
      body: _loading
          ? Center(child: Text(l10n.loading))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.referralCode,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _code ?? '—',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Баллы: $_points'),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _copyCode,
                    icon: const Icon(Icons.copy),
                    label: Text(l10n.copyCode),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _copyCode,
                    icon: const Icon(Icons.share),
                    label: Text(l10n.shareCode),
                  ),
                ],
              ),
            ),
    );
  }
}
