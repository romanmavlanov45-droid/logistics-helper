import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentUrlLauncher {
  static Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (kIsWeb) {
      return launchUrl(uri, webOnlyWindowName: '_self');
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
