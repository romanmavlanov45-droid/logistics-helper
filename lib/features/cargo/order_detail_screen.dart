import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/yookassa_payment_service.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/cargo_order.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/order_payment_dialog.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  CargoOrder? _order;
  bool _loading = true;
  bool _actionLoading = false;
  bool _paymentEnabled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      ref.read(cargoNotifierProvider).fetchOrder(widget.orderId),
      YooKassaPaymentService.instance.isPaymentEnabled(),
    ]);
    final order = results[0] as CargoOrder?;
    final paymentEnabled = results[1] as bool;
    if (mounted) {
      setState(() {
        _order = order;
        _paymentEnabled = paymentEnabled;
        _loading = false;
      });
    }
  }

  Future<void> _accept() async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref.read(cargoNotifierProvider).acceptOrder(widget.orderId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.acceptOrder : l10n.error),
      ),
    );
    if (ok) Navigator.pop(context);
  }

  Future<void> _openPayment() async {
    final order = _order;
    if (order == null) return;
    await showOrderPaymentDialog(context, order, autoOpen: true);
    await _load();
  }

  Future<void> _release() async {
    setState(() => _actionLoading = true);
    final updated =
        await ref.read(cargoNotifierProvider).releaseOrder(widget.orderId);
    if (mounted) {
      setState(() {
        _order = updated ?? _order;
        _actionLoading = false;
      });
    }
  }

  Future<void> _refund() async {
    setState(() => _actionLoading = true);
    final updated =
        await ref.read(cargoNotifierProvider).refundOrder(widget.orderId);
    if (mounted) {
      setState(() {
        _order = updated ?? _order;
        _actionLoading = false;
      });
    }
  }

  String _paymentStatus(AppLocalizations l10n, CargoOrder order) {
    final status = order.paymentHoldStatus ?? order.escrowStatus;
    if (status == null) return '—';
    switch (status) {
      case 'pending':
        return l10n.paymentPending;
      case 'held':
        return l10n.paymentHeld;
      case 'captured':
      case 'released':
        return l10n.paymentCaptured;
      case 'refunded':
        return l10n.paymentRefunded;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orderDetails)),
      body: _loading
          ? Center(child: Text(l10n.loading))
          : _order == null
              ? Center(child: Text(l10n.error))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoRow(label: l10n.from, value: _order!.loadingAddress),
                      _InfoRow(label: l10n.to, value: _order!.unloadingAddress),
                      _InfoRow(
                        label: l10n.weight,
                        value: '${_order!.weightKg} кг',
                      ),
                      _InfoRow(
                        label: l10n.bodyType,
                        value: _order!.bodyType,
                      ),
                      _InfoRow(
                        label: l10n.price,
                        value: '${_order!.price} ${_order!.currency}',
                      ),
                      _InfoRow(
                        label: l10n.paymentTitle,
                        value: _paymentStatus(l10n, _order!),
                      ),
                      if (_order!.description != null)
                        _InfoRow(label: 'Описание', value: _order!.description!),
                      if (_order!.needsPayment && _paymentEnabled) ...[
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _openPayment,
                          icon: const Icon(Icons.payment_outlined),
                          label: Text(l10n.paymentPay),
                        ),
                      ],
                      const Spacer(),
                      FilledButton(
                        onPressed: _actionLoading ? null : _accept,
                        child: Text(l10n.acceptOrder),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _actionLoading ? null : _release,
                        child: Text(l10n.confirmDelivery),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _actionLoading ? null : _refund,
                        child: Text(l10n.cancelOrder),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: Text(label, style: Theme.of(context).textTheme.labelLarge),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
