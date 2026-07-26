import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/l10n/app_localizations.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ApiClient.instance.get('/payments/history');
      final list = response.data;
      _history = list is List
          ? list.cast<Map<String, dynamic>>()
          : [];
    } catch (_) {
      _history = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _initiatePayment() async {
    final l10n = AppLocalizations.of(context);
    try {
      await ApiClient.instance.post('/payments/initiate', data: {
        'amount': 1000,
        'currency': 'RUB',
        'description': 'Пополнение баланса',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Платёж инициирован')),
        );
        await _load();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payments)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _initiatePayment,
        icon: const Icon(Icons.add),
        label: const Text('Пополнить'),
      ),
      body: _loading
          ? Center(child: Text(l10n.loading))
          : _history.isEmpty
              ? const Center(child: Text('История платежей пуста'))
              : ListView.builder(
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    final item = _history[index];
                    return ListTile(
                      title: Text(item['description']?.toString() ?? 'Платёж'),
                      subtitle: Text(item['createdAt']?.toString() ?? ''),
                      trailing: Text(
                        '${item['amount']} ${item['currency'] ?? 'RUB'}',
                      ),
                    );
                  },
                ),
    );
  }
}
