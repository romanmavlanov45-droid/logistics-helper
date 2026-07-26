import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class MapMarker {
  const MapMarker({
    required this.point,
    required this.label,
    this.color = const Color(0xFF1565C0),
    this.radius = 10,
  });

  final LatLng point;
  final String label;
  final Color color;
  final double radius;
}

class MapRoute {
  const MapRoute({
    required this.points,
    this.color = const Color(0xFF1E3A5F),
    this.strokeWidth = 4,
  });

  final List<LatLng> points;
  final Color color;
  final double strokeWidth;
}

abstract class MapProvider {
  Widget buildMap({
    required BuildContext context,
    required List<MapMarker> markers,
    required List<MapRoute> routes,
    required LatLng? initialCenter,
    required double initialZoom,
    required void Function(LatLng point) onTap,
    required void Function(LatLng point) onLongPress,
  });

  Future<void> addMarker(LatLng point, String label);

  Future<void> addRoute(
    List<LatLng> points, {
    Color color = const Color(0xFF1E3A5F),
  });

  Future<void> centerOn(LatLng point, {double? zoom});
}
