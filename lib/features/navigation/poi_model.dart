import '../../core/l10n/app_localizations.dart';

enum PoiType {
  gas,
  parking,
  weighStation,
  border,
}

extension PoiTypeX on PoiType {
  String get apiValue {
    switch (this) {
      case PoiType.gas:
        return 'gas';
      case PoiType.parking:
        return 'parking';
      case PoiType.weighStation:
        return 'weigh_station';
      case PoiType.border:
        return 'border';
    }
  }

  String labelRu(AppLocalizations l10n) {
    switch (this) {
      case PoiType.gas:
        return l10n.gasStation;
      case PoiType.parking:
        return l10n.parking;
      case PoiType.weighStation:
        return l10n.weighStation;
      case PoiType.border:
        return l10n.border;
    }
  }
}

class PoiMarker {
  const PoiMarker({
    required this.id,
    required this.type,
    required this.name,
    required this.lat,
    required this.lng,
  });

  final String id;
  final PoiType type;
  final String name;
  final double lat;
  final double lng;

  factory PoiMarker.fromJson(Map<String, dynamic> json) => PoiMarker(
        id: json['id'] as String,
        type: _parseType(json['type'] as String?),
        name: json['name'] as String? ?? '',
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );

  static PoiType _parseType(String? value) {
    switch (value) {
      case 'parking':
        return PoiType.parking;
      case 'weigh_station':
        return PoiType.weighStation;
      case 'border':
        return PoiType.border;
      default:
        return PoiType.gas;
    }
  }
}
