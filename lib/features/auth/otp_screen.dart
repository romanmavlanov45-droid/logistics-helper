import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/routes/app_routes.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final debugCode = ref.read(authNotifierProvider).lastOtpDebugCode;
      if (debugCode != null && debugCode.isNotEmpty) {
        _codeController.text = debugCode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dev-режим: SMS не отправляется. Код: $debugCode'),
            duration: const Duration(seconds: 12),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final auth = ref.read(authNotifierProvider);
    final ok = await auth.verifyOtp(widget.phone, _codeController.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? AppLocalizations.of(context).error),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authNotifierProvider);
    final debugCode = auth.lastOtpDebugCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.verify)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.enterOtp, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(widget.phone, style: Theme.of(context).textTheme.bodySmall),
            if (debugCode != null) ...[
              const SizedBox(height: 12),
              Text(
                'SMS в этом окружении не отправляется.\nКод для входа: $debugCode',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
            const SizedBox(height: 24),
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: auth.isLoading ? null : _verify,
              child: auth.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.verify),
            ),
          ],
        ),
      ),
    );
  }
}
