import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../core/l10n/app_localizations.dart';
import '../core/maps/map_engine_type.dart';
import '../core/providers/map_providers.dart';
import '../providers/map_provider.dart';

/// Карта через [MapProviderSelector] и [MapProvider.buildMap].
class SelectorMapView extends ConsumerStatefulWidget {
  const SelectorMapView({
    super.key,
    required this.initialCenter,
    this.initialZoom = 10,
    this.markers = const [],
    this.routes = const [],
    this.myLocationEnabled = false,
    this.onTap,
    this.onLongPress,
    this.showEngineBadge = true,
  });

  final LatLng initialCenter;
  final double initialZoom;
  final List<MapMarker> markers;
  final List<MapRoute> routes;
  final bool myLocationEnabled;
  final void Function(LatLng point)? onTap;
  final void Function(LatLng point)? onLongPress;
  final bool showEngineBadge;

  @override
  ConsumerState<SelectorMapView> createState() => _SelectorMapViewState();
}

class _SelectorMapViewState extends ConsumerState<SelectorMapView> {
  MapEngine? _engine;
  MapProvider? _provider;

  @override
  void initState() {
    super.initState();
    _resolveProvider();
  }

  Future<void> _resolveProvider() async {
    final selector = ref.read(mapProviderSelectorProvider);
    final preference = ref.read(mapEnginePreferenceProvider);

    final selection = await selector.resolve(
      myLocationEnabled: widget.myLocationEnabled,
      preference: preference,
    );

    if (!mounted) return;

    setState(() {
      _engine = selection.engine;
      _provider = selection.provider;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(mapEnginePreferenceProvider, (_, __) {
      _resolveProvider();
    });

    final engine = _engine;
    final provider = _provider;

    if (engine == null || provider == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        Positioned.fill(
          child: provider.buildMap(
            context: context,
            markers: widget.markers,
            routes: widget.routes,
            initialCenter: widget.initialCenter,
            initialZoom: widget.initialZoom,
            onTap: widget.onTap ?? (_) {},
            onLongPress: widget.onLongPress ?? (_) {},
          ),
        ),
        if (widget.showEngineBadge)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  _engineLabel(context, engine),
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _engineLabel(BuildContext context, MapEngine engine) {
    switch (engine) {
      case MapEngine.maplibre:
        return AppLocalizations.of(context).settingsMapTypeMaplibre;
      case MapEngine.flutterMap:
        return AppLocalizations.of(context).settingsMapTypeOsm;
    }
  }
}
