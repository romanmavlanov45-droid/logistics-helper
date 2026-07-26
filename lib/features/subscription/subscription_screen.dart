import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/yookassa_payment_service.dart';
import '../../core/l10n/app_localizations.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  List<Map<String, dynamic>> _tiers = [];
  bool _loading = true;
  bool _paying = false;
  bool _paymentEnabled = false;
  String _currency = 'RUB';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ApiClient.instance.get('/subscription/tiers'),
        YooKassaPaymentService.instance.isPaymentEnabled(forceRefresh: true),
      ]);
      final response = results[0] as dynamic;
      final list = response.data;
      _paymentEnabled = results[1] as bool;
      if (list is List && list.isNotEmpty) {
        _tiers = list.cast<Map<String, dynamic>>();
        _currency = _tiers.first['currency']?.toString() ?? 'RUB';
      } else {
        _tiers = _defaultTiers();
      }
    } catch (_) {
      _tiers = _defaultTiers();
      _paymentEnabled = false;
    }
    if (mounted) setState(() => _loading = false);
  }

  List<Map<String, dynamic>> _defaultTiers() => [
        {'id': 'BASIC', 'name': 'basic', 'price': 0, 'currency': 'RUB'},
        {'id': 'PRO', 'name': 'pro', 'price': 499, 'currency': 'RUB'},
        {'id': 'PREMIUM', 'name': 'premium', 'price': 999, 'currency': 'RUB'},
      ];

  String _currencySuffix(String code) => switch (code) {
        'KZT' => '₸',
        'UZS' => "so'm",
        'GEL' => '₾',
        'TJS' => 'SM',
        _ => '₽',
      };

  Future<void> _subscribe(String tierId, num price, String tierName) async {
    final l10n = AppLocalizations.of(context);
    final amount = price.toDouble();

    if (amount <= 0) {
      try {
        await ApiClient.instance.post('/subscription/subscribe', data: {
          'tierId': tierId,
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.subscribe}: $tierId')),
          );
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.error)),
          );
        }
      }
      return;
    }

    if (!_paymentEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Оплата временно недоступна')),
        );
      }
      return;
    }

    setState(() => _paying = true);
    try {
      await YooKassaPaymentService.instance.createAndOpenCheckout(
        amount: amount,
        description: 'Подписка $tierName ($tierId)',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Открыта страница оплаты. После оплаты вернитесь в приложение.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.error)),
        );
      }
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  String _tierName(String name, AppLocalizations l10n) {
    switch (name) {
      case 'pro':
        return l10n.proTier;
      case 'premium':
        return l10n.premiumTier;
      default:
        return l10n.basicTier;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.subscription)),
      body: _loading
          ? Center(child: Text(l10n.loading))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!_paymentEnabled)
                  Card(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Оплата временно недоступна'),
                      subtitle: Text(
                        'Ключи YooKassa не настроены на сервере. Платные тарифы скрыты.',
                      ),
                    ),
                  ),
                if (!_paymentEnabled) const SizedBox(height: 12),
                ..._tiers.map((tier) {
                  final name = tier['name']?.toString() ?? 'basic';
                  final price = tier['price'] is num
                      ? tier['price'] as num
                      : num.tryParse('${tier['price']}') ?? 0;
                  final tierId = tier['id']?.toString() ?? name.toUpperCase();
                  final cur = tier['currency']?.toString() ?? _currency;
                  final isPaid = price > 0;
                  // Платные тарифы скрываем, если оплата выключена на сервере.
                  if (isPaid && !_paymentEnabled) {
                    return const SizedBox.shrink();
                  }
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(_tierName(name, l10n)),
                      subtitle: Text('$price ${_currencySuffix(cur)}/мес'),
                      trailing: FilledButton(
                        onPressed: _paying
                            ? null
                            : () => _subscribe(
                                  tierId,
                                  price,
                                  _tierName(name, l10n),
                                ),
                        child: _paying
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.subscribe),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
