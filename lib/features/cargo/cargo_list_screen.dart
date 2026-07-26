import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/ad_banner.dart';
import 'cargo_filters.dart';

class CargoListScreen extends ConsumerStatefulWidget {
  const CargoListScreen({super.key});

  @override
  ConsumerState<CargoListScreen> createState() => _CargoListScreenState();
}

class _CargoListScreenState extends ConsumerState<CargoListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cargoNotifierProvider).fetchOrders();
    });
  }

  Future<void> _showFilters() async {
    final provider = ref.read(cargoNotifierProvider);
    final l10n = AppLocalizations.of(context);
    var filters = provider.filters;

    final bodyController = TextEditingController(text: filters.bodyType ?? '');
    final minPriceController = TextEditingController(
      text: filters.minPrice?.toString() ?? '',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.filters, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: bodyController,
              decoration: InputDecoration(labelText: l10n.bodyType),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minPriceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: '${l10n.price} (мин.)'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      provider.setFilters(const CargoFilters());
                      Navigator.pop(ctx);
                      provider.fetchOrders();
                    },
                    child: Text(l10n.resetFilters),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      provider.setFilters(
                        CargoFilters(
                          bodyType: bodyController.text.trim().isEmpty
                              ? null
                              : bodyController.text.trim(),
                          minPrice: double.tryParse(minPriceController.text),
                        ),
                      );
                      Navigator.pop(ctx);
                      provider.fetchOrders();
                    },
                    child: Text(l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cargo = ref.watch(cargoNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cargo),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          const AdBanner(),
          Expanded(
            child: cargo.isLoading
                ? Center(child: Text(l10n.loading))
                : cargo.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.error),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: cargo.fetchOrders,
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      )
                    : cargo.orders.isEmpty
                        ? Center(child: Text(l10n.noOrders))
                        : RefreshIndicator(
                            onRefresh: cargo.fetchOrders,
                            child: ListView.builder(
                              itemCount: cargo.orders.length,
                              itemBuilder: (context, index) {
                                final order = cargo.orders[index];
                                return ListTile(
                                  title: Text(order.loadingAddress),
                                  subtitle: Text(
                                    '→ ${order.unloadingAddress}\n'
                                    '${order.weightKg} кг · ${order.price} ${order.currency}',
                                  ),
                                  isThreeLine: true,
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.orderDetail,
                                    arguments: order.id,
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
