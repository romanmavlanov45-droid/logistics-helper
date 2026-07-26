import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';

import 'package:latlong2/latlong.dart';



import '../../core/api/api_client.dart';

import '../../core/l10n/app_localizations.dart';

import '../../providers/map_provider.dart';

import '../../widgets/selector_map_view.dart';

import 'poi_model.dart';



class MapScreen extends StatefulWidget {

  const MapScreen({super.key});



  @override

  State<MapScreen> createState() => _MapScreenState();

}



class _MapScreenState extends State<MapScreen> {

  LatLng? _currentPosition;

  List<PoiMarker> _pois = [];

  List<LatLng> _routePoints = [];

  final Set<PoiType> _visibleTypes = PoiType.values.toSet();

  bool _loading = true;



  @override

  void initState() {

    super.initState();

    _init();

  }



  Future<void> _init() async {

    await _loadPosition();

    await _loadPois();

    await _loadRoute();

    if (mounted) setState(() => _loading = false);

  }



  Future<void> _loadPosition() async {

    final permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {

      await Geolocator.requestPermission();

    }

    try {

      final pos = await Geolocator.getCurrentPosition();

      _currentPosition = LatLng(pos.latitude, pos.longitude);

    } catch (_) {

      _currentPosition = const LatLng(55.7558, 37.6173);

    }

  }



  Future<void> _loadPois() async {

    try {

      final response = await ApiClient.instance.get(

        '/navigation/poi',

        queryParameters: {

          'types': _visibleTypes.map((t) => t.apiValue).join(','),

          if (_currentPosition != null) ...{

            'lat': _currentPosition!.latitude,

            'lng': _currentPosition!.longitude,

            'radiusKm': 50,

          },

        },

      );

      final list = response.data;

      _pois = [];

      if (list is List) {

        for (final item in list) {

          _pois.add(PoiMarker.fromJson(item as Map<String, dynamic>));

        }

      }

    } catch (_) {

      _pois = [];

    }

  }



  Future<void> _loadRoute() async {

    if (_currentPosition == null) return;

    try {

      final response = await ApiClient.instance.get(

        '/navigation/route',

        queryParameters: {

          'fromLat': _currentPosition!.latitude,

          'fromLng': _currentPosition!.longitude,

          'toLat': 55.75,

          'toLng': 37.62,

        },

      );

      final coords = response.data?['coordinates'] as List?;

      _routePoints = coords

              ?.map((c) => LatLng(

                    (c[1] as num).toDouble(),

                    (c[0] as num).toDouble(),

                  ))

              .toList() ??

          [];

    } catch (_) {

      _routePoints = [];

    }

  }



  List<MapMarker> get _markers {

    return _pois

        .map(

          (poi) => MapMarker(

            point: LatLng(poi.lat, poi.lng),

            label: poi.name,

            color: _poiColor(poi.type),

            radius: 8,

          ),

        )

        .toList();

  }



  List<MapRoute> get _routes {

    if (_routePoints.length < 2) return const [];

    return [

      MapRoute(

        points: _routePoints,

        color: const Color(0xFF1565C0),

      ),

    ];

  }



  Color _poiColor(PoiType type) {

    switch (type) {

      case PoiType.gas:

        return const Color(0xFFF9A825);

      case PoiType.parking:

        return const Color(0xFF5E35B1);

      case PoiType.weighStation:

        return const Color(0xFFEF6C00);

      case PoiType.border:

        return const Color(0xFF00838F);

    }

  }



  Future<void> _refresh() async {

    setState(() => _loading = true);

    await _loadPois();

    await _loadRoute();

    if (mounted) setState(() => _loading = false);

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context);

    final center = _currentPosition ?? const LatLng(55.7558, 37.6173);



    return Scaffold(

      appBar: AppBar(

        title: Text(l10n.map),

        actions: [

          IconButton(

            icon: const Icon(Icons.refresh),

            onPressed: _refresh,

          ),

        ],

      ),

      body: _loading

          ? Center(child: Text(l10n.loading))

          : Column(

              children: [

                SingleChildScrollView(

                  scrollDirection: Axis.horizontal,

                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

                  child: Row(

                    children: PoiType.values.map((type) {

                      final selected = _visibleTypes.contains(type);

                      return Padding(

                        padding: const EdgeInsets.symmetric(horizontal: 4),

                        child: FilterChip(

                          label: Text(type.labelRu(l10n)),

                          selected: selected,

                          onSelected: (v) async {

                            setState(() {

                              if (v) {

                                _visibleTypes.add(type);

                              } else {

                                _visibleTypes.remove(type);

                              }

                            });

                            await _loadPois();

                            if (mounted) setState(() {});

                          },

                        ),

                      );

                    }).toList(),

                  ),

                ),

                Expanded(

                  child: SelectorMapView(

                    initialCenter: center,

                    initialZoom: 10,

                    markers: _markers,

                    routes: _routes,

                    myLocationEnabled: true,

                  ),

                ),

              ],

            ),

    );

  }

}


