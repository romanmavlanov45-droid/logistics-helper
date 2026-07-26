import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/offline_tile_source.dart';

/// Локальные офлайн-пакеты: PNG tile-кэш и MBTiles.
class OfflineMapsService {
  OfflineMapsService(this._prefs);

  final SharedPreferences _prefs;

  static const _downloadedKey = 'offline_maps_downloaded';

  Set<String> getDownloadedRegionIds() {
    return _prefs.getStringList(_downloadedKey)?.toSet() ?? {};
  }

  Future<void> markRegionDownloaded(String regionId) async {
    final ids = getDownloadedRegionIds().toList()..add(regionId);
    await _prefs.setStringList(_downloadedKey, ids.toSet().toList());
  }

  Future<Directory> _mapsDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final mapsDir = Directory('${dir.path}/offline_maps');
    if (!await mapsDir.exists()) {
      await mapsDir.create(recursive: true);
    }
    return mapsDir;
  }

  Future<File> regionFile(String regionId) async {
    final mapsDir = await _mapsDirectory();
    return File('${mapsDir.path}/$regionId.mbtiles');
  }

  /// Каталог файлового кэша тайлов: `{z}/{x}/{y}.png`.
  Future<Directory> flutterTilesCacheDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${dir.path}/offline_tiles');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  Future<String?> resolveFlutterOfflineTilesPath() async {
    final cacheDir = await flutterTilesCacheDirectory();
    if (await _hasPngTiles(cacheDir)) {
      return cacheDir.path;
    }
    return null;
  }

  Future<String?> resolveValidMbtilesPath() async {
    final mapsDir = await _mapsDirectory();
    if (!await mapsDir.exists()) return null;

    final preferred = getDownloadedRegionIds();
    for (final regionId in preferred) {
      final file = await regionFile(regionId);
      if (await _isValidMbtiles(file)) return file.path;
    }

    await for (final entity in mapsDir.list()) {
      if (entity is! File) continue;
      if (!entity.path.toLowerCase().endsWith('.mbtiles')) continue;
      if (await _isValidMbtiles(entity)) return entity.path;
    }

    return null;
  }

  /// MBTiles (приоритет) или PNG tile-кэш.
  Future<OfflineTileSource?> resolveOfflineTileSource() async {
    final mbtilesPath = await resolveValidMbtilesPath();
    if (mbtilesPath != null) {
      return OfflineTileSource(
        kind: OfflineTileKind.mbtiles,
        path: mbtilesPath,
      );
    }

    final tilesPath = await resolveFlutterOfflineTilesPath();
    if (tilesPath != null) {
      return OfflineTileSource(
        kind: OfflineTileKind.fileCache,
        path: tilesPath,
      );
    }

    return null;
  }

  Future<bool> hasOfflineTiles() async {
    return await resolveOfflineTileSource() != null;
  }

  /// JSON-стиль MapLibre для локального MBTiles.
  Future<String?> buildOfflineStyleJson() async {
    final path = await resolveValidMbtilesPath();
    if (path == null) return null;
    return _mbtilesRasterStyle(path);
  }

  /// Онлайн-стиль или офлайн MBTiles.
  Future<String> resolveMapStyle({required String onlineStyleUrl}) async {
    final offline = await buildOfflineStyleJson();
    return offline ?? onlineStyleUrl;
  }

  String _mbtilesRasterStyle(String absolutePath) {
    final normalized = absolutePath.replaceAll('\\', '/');
    return jsonEncode({
      'version': 8,
      'name': 'Logistics Offline',
      'sources': {
        'offline-mbtiles': {
          'type': 'raster',
          'tiles': ['mbtiles://$normalized'],
          'tileSize': 256,
          'maxzoom': 16,
        },
      },
      'layers': [
        {
          'id': 'offline-raster',
          'type': 'raster',
          'source': 'offline-mbtiles',
        },
      ],
    });
  }

  Future<bool> _isValidMbtiles(File file) async {
    if (!await file.exists()) return false;

    final bytes = await file.openRead(0, 16).fold<List<int>>(
          [],
          (prev, chunk) => [...prev, ...chunk],
        );
    if (bytes.length < 15) return false;

    final header = String.fromCharCodes(bytes.sublist(0, 15));
    if (header == 'SQLite format 3') return true;

    return false;
  }

  Future<bool> _hasPngTiles(Directory directory) async {
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File && entity.path.toLowerCase().endsWith('.png')) {
        return true;
      }
    }
    return false;
  }
}
