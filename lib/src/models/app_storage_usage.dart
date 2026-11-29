import '../utils/byte_formatter.dart';

/// Storage space consumed specifically by the current host application.
class AppStorageUsage {
  /// Bytes consumed by application binaries / executable code.
  final int appSize;

  /// Bytes consumed by application documents and user data.
  final int dataSize;

  /// Bytes consumed by temporary files and cached assets.
  final int cacheSize;

  /// Total storage consumed by this app (`appSize + dataSize + cacheSize`).
  final int totalBytes;

  /// Creates an [AppStorageUsage] snapshot.
  const AppStorageUsage({
    required this.appSize,
    required this.dataSize,
    required this.cacheSize,
    required this.totalBytes,
  });

  /// Formatted total storage consumed by this app (e.g. "124.50 MB").
  String get formattedTotal => ByteFormatter.format(totalBytes);

  /// Formatted binary code size (e.g. "45.20 MB").
  String get formattedApp => ByteFormatter.format(appSize);

  /// Formatted user data size (e.g. "68.30 MB").
  String get formattedData => ByteFormatter.format(dataSize);

  /// Formatted cache size (e.g. "11.00 MB").
  String get formattedCache => ByteFormatter.format(cacheSize);

  /// Deserializes an [AppStorageUsage] from a map.
  factory AppStorageUsage.fromMap(Map<dynamic, dynamic> map) {
    final app = (map['appSize'] as num?)?.toInt() ?? 0;
    final data = (map['dataSize'] as num?)?.toInt() ?? 0;
    final cache = (map['cacheSize'] as num?)?.toInt() ?? 0;
    final total = (map['totalBytes'] as num?)?.toInt() ?? (app + data + cache);

    return AppStorageUsage(
      appSize: app,
      dataSize: data,
      cacheSize: cache,
      totalBytes: total,
    );
  }

  /// Serializes this [AppStorageUsage] into a map.
  Map<String, dynamic> toMap() {
    return {
      'appSize': appSize,
      'dataSize': dataSize,
      'cacheSize': cacheSize,
      'totalBytes': totalBytes,
      'formattedTotal': formattedTotal,
      'formattedApp': formattedApp,
      'formattedData': formattedData,
      'formattedCache': formattedCache,
    };
  }

  @override
  String toString() =>
      'AppStorageUsage(total: $formattedTotal, app: $formattedApp, data: $formattedData, cache: $formattedCache)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppStorageUsage &&
          runtimeType == other.runtimeType &&
          appSize == other.appSize &&
          dataSize == other.dataSize &&
          cacheSize == other.cacheSize &&
          totalBytes == other.totalBytes;

  @override
  int get hashCode =>
      appSize.hashCode ^ dataSize.hashCode ^ cacheSize.hashCode ^ totalBytes.hashCode;
}
