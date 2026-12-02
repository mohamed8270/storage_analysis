import '../utils/byte_formatter.dart';

/// Aggregated size and item count statistics for a directory.
class DirectorySize {
  /// The absolute directory path inspected.
  final String path;

  /// Total aggregate size in bytes of all contained files.
  final int totalBytes;

  /// Total number of files contained in the directory (and subdirectories if recursive).
  final int fileCount;

  /// Total number of subdirectories contained.
  final int directoryCount;

  /// Creates a [DirectorySize] snapshot.
  const DirectorySize({
    required this.path,
    required this.totalBytes,
    required this.fileCount,
    required this.directoryCount,
  });

  /// Formatted total size string (e.g. "1.25 GB").
  String get formattedTotal => ByteFormatter.format(totalBytes);

  // --- Numeric Unit Getters ---

  /// Total folder size converted to [unit].
  double totalIn(StorageUnit unit) => totalBytes.toStorageUnit(unit);

  /// Total folder size in Kilobytes (Decimal).
  double get totalKB => totalBytes.toKB;

  /// Total folder size in Megabytes (Decimal).
  double get totalMB => totalBytes.toMB;

  /// Total folder size in Gigabytes (Decimal).
  double get totalGB => totalBytes.toGB;

  /// Total folder size in Terabytes (Decimal).
  double get totalTB => totalBytes.toTB;

  /// Total folder size in Mebibytes (Binary).
  double get totalMiB => totalBytes.toMiB;

  /// Total folder size in Gibibytes (Binary).
  double get totalGiB => totalBytes.toGiB;

  /// Deserializes a [DirectorySize] from a map.
  factory DirectorySize.fromMap(Map<dynamic, dynamic> map) {
    return DirectorySize(
      path: map['path'] as String? ?? '',
      totalBytes: (map['totalBytes'] as num?)?.toInt() ?? 0,
      fileCount: (map['fileCount'] as num?)?.toInt() ?? 0,
      directoryCount: (map['directoryCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// Serializes this [DirectorySize] into a map.
  Map<String, dynamic> toMap() {
    return {
      'path': path,
      'totalBytes': totalBytes,
      'fileCount': fileCount,
      'directoryCount': directoryCount,
      'formattedTotal': formattedTotal,
    };
  }

  @override
  String toString() =>
      'DirectorySize(path: $path, total: $formattedTotal, files: $fileCount, dirs: $directoryCount)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DirectorySize &&
          runtimeType == other.runtimeType &&
          path == other.path &&
          totalBytes == other.totalBytes &&
          fileCount == other.fileCount &&
          directoryCount == other.directoryCount;

  @override
  int get hashCode => path.hashCode ^ totalBytes.hashCode ^ fileCount.hashCode ^ directoryCount.hashCode;
}
