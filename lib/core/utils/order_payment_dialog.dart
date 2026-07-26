import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/cargo_order.dart';
import 'payment_url_launcher.dart';

Future<bool> showOrderPaymentDialog(
  BuildContext context,
  CargoOrder order, {
  bool autoOpen = false,
}) async {
  final url = order.paymentUrl;
  if (url == null || url.isEmpty) return false;
  final l10n = AppLocalizations.of(context);

  if (autoOpen) {
    return PaymentUrlLauncher.open(url);
  }

  final shouldOpen = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.paymentGoToPay),
      content: Text(l10n.paymentRequired),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.paymentPay),
        ),
      ],
    ),
  );

  if (shouldOpen == true) {
    return PaymentUrlLauncher.open(url);
  }
  return false;
}
