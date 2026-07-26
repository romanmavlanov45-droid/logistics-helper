import 'package:flutter/material.dart';

import '../core/api/api_client.dart';
import '../core/l10n/app_localizations.dart';

/// Ad banner widget with mandatory "Реклама" label.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key, this.placement = 'home_top'});

  final String placement;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  Map<String, dynamic>? _ad;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ApiClient.instance.get(
        '/ads/banner',
        queryParameters: {'placement': widget.placement},
      );
      if (mounted) {
        setState(() => _ad = response.data as Map<String, dynamic>?);
      }
    } catch (_) {
      if (mounted) setState(() => _hidden = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hidden || _ad == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final title = _ad!['title']?.toString() ?? 'Спонсорское объявление';
    final imageUrl = _ad!['imageUrl']?.toString();

    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Text(
              l10n.adLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ),
          ListTile(
            leading: imageUrl != null
                ? Image.network(imageUrl, width: 48, height: 48, fit: BoxFit.cover)
                : const Icon(Icons.campaign),
            title: Text(title),
            subtitle: Text(_ad!['description']?.toString() ?? ''),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
