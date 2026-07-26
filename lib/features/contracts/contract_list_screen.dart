import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/l10n/app_localizations.dart';

class ContractListScreen extends StatefulWidget {
  const ContractListScreen({super.key});

  @override
  State<ContractListScreen> createState() => _ContractListScreenState();
}

class _ContractListScreenState extends State<ContractListScreen> {
  List<Map<String, dynamic>> _contracts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ApiClient.instance.get('/contracts');
      final list = response.data;
      _contracts = list is List
          ? list.cast<Map<String, dynamic>>()
          : [];
    } catch (_) {
      _contracts = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contracts)),
      body: _loading
          ? Center(child: Text(l10n.loading))
          : _contracts.isEmpty
              ? const Center(child: Text('Договоры не найдены'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _contracts.length,
                    itemBuilder: (context, index) {
                      final c = _contracts[index];
                      return ListTile(
                        leading: const Icon(Icons.description),
                        title: Text(c['title']?.toString() ?? 'Договор'),
                        subtitle: Text(c['status']?.toString() ?? ''),
                        trailing: Text(c['date']?.toString() ?? ''),
                        onTap: () {},
                      );
                    },
                  ),
                ),
    );
  }
}
