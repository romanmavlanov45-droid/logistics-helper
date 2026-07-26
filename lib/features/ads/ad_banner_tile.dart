import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../widgets/ad_banner.dart';

/// Feature-level ad banner wrapper (re-exports shared widget).
class AdsBannerTile extends StatelessWidget {
  const AdsBannerTile({super.key, this.placement = 'cargo_list'});

  final String placement;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            AppLocalizations.of(context).adLabel,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        AdBanner(placement: placement),
      ],
    );
  }
}
