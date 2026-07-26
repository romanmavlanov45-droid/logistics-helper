import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:sqflite/sqflite.dart';

/// TileProvider для локального MBTiles (SQLite).
class MbTilesTileProvider extends TileProvider {
  MbTilesTileProvider(this.path);

  final String path;
  Database? _db;

  Future<Database> database() async {
    return _db ??= await openDatabase(path, readOnly: true);
  }

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MbTilesImageProvider(
      provider: this,
      z: coordinates.z,
      x: coordinates.x,
      y: coordinates.y,
    );
  }

  Future<void> disposeProvider() async {
    await _db?.close();
    _db = null;
  }
}

class MbTilesImageProvider extends ImageProvider<MbTilesImageProvider> {
  const MbTilesImageProvider({
    required this.provider,
    required this.z,
    required this.x,
    required this.y,
  });

  final MbTilesTileProvider provider;
  final int z;
  final int x;
  final int y;

  @override
  Future<MbTilesImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture(this);
  }

  @override
  ImageStreamCompleter loadImage(
    MbTilesImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadCodec(key, decode),
      scale: 1,
    );
  }

  Future<ui.Codec> _loadCodec(
    MbTilesImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    final bytes = await _loadTileBytes();
    if (bytes == null || bytes.isEmpty) {
      return decode(await _transparentPngBuffer());
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  Future<ui.ImmutableBuffer> _transparentPngBuffer() async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, 256, 256),
      ui.Paint()..color = const ui.Color(0x00000000),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(1, 1);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return ui.ImmutableBuffer.fromUint8List(byteData!.buffer.asUint8List());
  }

  Future<Uint8List?> _loadTileBytes() async {
    try {
      final db = await provider.database();
      final tmsY = (1 << z) - 1 - y;
      final rows = await db.query(
        'tiles',
        columns: ['tile_data'],
        where: 'zoom_level = ? AND tile_column = ? AND tile_row = ?',
        whereArgs: [z, x, tmsY],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final data = rows.first['tile_data'];
      if (data is Uint8List) return data;
      if (data is List<int>) return Uint8List.fromList(data);
      return null;
    } catch (_) {
      return null;
    }
  }
}
