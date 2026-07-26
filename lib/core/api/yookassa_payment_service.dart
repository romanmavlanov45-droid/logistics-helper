import 'package:url_launcher/url_launcher.dart';

import '../api/api_client.dart';

/// Оплата через сервер (ключи YooKassa только на NestJS).
class YooKassaPaymentService {
  YooKassaPaymentService._();
  static final YooKassaPaymentService instance = YooKassaPaymentService._();

  bool? _enabledCache;

  /// Есть ли рабочие ключи YooKassa на сервере.
  Future<bool> isPaymentEnabled({bool forceRefresh = false}) async {
    if (!forceRefresh && _enabledCache != null) return _enabledCache!;
    try {
      final response = await ApiClient.instance.get('/payment/status');
      final data = response.data;
      if (data is Map) {
        final enabled = data['enabled'] == true || data['yookassa'] == true;
        _enabledCache = enabled;
        return enabled;
      }
    } catch (_) {
      try {
        final response =
            await ApiClient.instance.get('/subscription/payment-methods');
        final data = response.data;
        if (data is Map) {
          final enabled = data['yookassa'] == true;
          _enabledCache = enabled;
          return enabled;
        }
      } catch (_) {}
    }
    _enabledCache = false;
    return false;
  }

  /// Создаёт платёж на сервере и открывает [confirmation_url].
  Future<String> createAndOpenCheckout({
    required double amount,
    required String description,
  }) async {
    final url = await createCheckout(amount: amount, description: description);
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      throw Exception('Не удалось открыть страницу оплаты');
    }
    return url;
  }

  /// Только создаёт платёж, возвращает confirmation_url (без открытия браузера).
  Future<String> createCheckout({
    required double amount,
    required String description,
  }) async {
    final enabled = await isPaymentEnabled();
    if (!enabled) {
      throw Exception('Payment disabled');
    }

    final response = await ApiClient.instance.post<Map<String, dynamic>>(
      '/payment/yookassa/create',
      data: {
        'amount': amount,
        'description': description,
      },
    );
    final data = response.data;
    final url = data?['confirmation_url']?.toString();
    if (url == null || url.isEmpty) {
      throw Exception('Сервер не вернул confirmation_url');
    }
    return url;
  }
}
