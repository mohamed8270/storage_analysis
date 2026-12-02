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

  // --- Numeric Unit Getters ---

  /// Binary code size in the given [unit].
  double appIn(StorageUnit unit) => appSize.toStorageUnit(unit);

  /// User data size in the given [unit].
  double dataIn(StorageUnit unit) => dataSize.toStorageUnit(unit);

  /// Cache size in the given [unit].
  double cacheIn(StorageUnit unit) => cacheSize.toStorageUnit(unit);

  /// Total app storage footprint in the given [unit].
  double totalIn(StorageUnit unit) => totalBytes.toStorageUnit(unit);

  /// Binary code size in Kilobytes (Decimal).
  double get appKB => appSize.toKB;

  /// User data size in Kilobytes (Decimal).
  double get dataKB => dataSize.toKB;

  /// Cache size in Kilobytes (Decimal).
  double get cacheKB => cacheSize.toKB;

  /// Total app storage footprint in Kilobytes (Decimal).
  double get totalKB => totalBytes.toKB;

  /// Binary code size in Megabytes (Decimal).
  double get appMB => appSize.toMB;

  /// User data size in Megabytes (Decimal).
  double get dataMB => dataSize.toMB;

  /// Cache size in Megabytes (Decimal).
  double get cacheMB => cacheSize.toMB;

  /// Total app storage footprint in Megabytes (Decimal).
  double get totalMB => totalBytes.toMB;

  /// Binary code size in Gigabytes (Decimal).
  double get appGB => appSize.toGB;

  /// User data size in Gigabytes (Decimal).
  double get dataGB => dataSize.toGB;

  /// Cache size in Gigabytes (Decimal).
  double get cacheGB => cacheSize.toGB;

  /// Total app storage footprint in Gigabytes (Decimal).
  double get totalGB => totalBytes.toGB;

  /// Binary code size in Mebibytes (Binary).
  double get appMiB => appSize.toMiB;

  /// User data size in Mebibytes (Binary).
  double get dataMiB => dataSize.toMiB;

  /// Cache size in Mebibytes (Binary).
  double get cacheMiB => cacheSize.toMiB;

  /// Total app storage footprint in Mebibytes (Binary).
  double get totalMiB => totalBytes.toMiB;

  /// Binary code size in Gibibytes (Binary).
  double get appGiB => appSize.toGiB;

  /// User data size in Gibibytes (Binary).
  double get dataGiB => dataSize.toGiB;

  /// Cache size in Gibibytes (Binary).
  double get cacheGiB => cacheSize.toGiB;

  /// Total app storage footprint in Gibibytes (Binary).
  double get totalGiB => totalBytes.toGiB;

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
