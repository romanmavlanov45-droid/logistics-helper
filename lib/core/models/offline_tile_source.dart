enum OfflineTileKind {
  fileCache,
  mbtiles,
}

class OfflineTileSource {
  const OfflineTileSource({
    required this.kind,
    required this.path,
  });

  final OfflineTileKind kind;
  final String path;
}
