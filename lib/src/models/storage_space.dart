import '../utils/byte_formatter.dart';

/// Represents capacity, available space, and usage metrics for a storage device or volume.
class StorageSpace {
  /// Total capacity in bytes.
  final int totalBytes;

  /// Space in bytes currently available for use (taking purgeable caches into account when supported).
  final int availableBytes;

  /// Space in bytes currently used. Defaults to `totalBytes - availableBytes`.
  final int usedBytes;

  /// Raw unallocated free bytes (may differ from [availableBytes] on systems like iOS/macOS with purgeable space).
  final int? freeBytes;

  /// Configured threshold in bytes below which the storage is considered low on space.
  final int? thresholdBytes;

  /// Creates a new [StorageSpace] metric instance.
  StorageSpace({
    required this.totalBytes,
    required this.availableBytes,
    int? usedBytes,
    this.freeBytes,
    this.thresholdBytes,
  }) : usedBytes = usedBytes ?? (totalBytes >= availableBytes ? totalBytes - availableBytes : 0);

  /// Percentage of storage currently used, ranging from 0.0 to 100.0.
  double get usedPercent {
    if (totalBytes <= 0) return 0.0;
    return ((usedBytes / totalBytes) * 100.0).clamp(0.0, 100.0);
  }

  /// Percentage of storage currently available, ranging from 0.0 to 100.0.
  double get availablePercent {
    if (totalBytes <= 0) return 0.0;
    return ((availableBytes / totalBytes) * 100.0).clamp(0.0, 100.0);
  }

  /// Whether the volume is running low on space.
  ///
  /// If [thresholdBytes] is specified, returns `true` when [availableBytes] <= [thresholdBytes].
  /// Otherwise, defaults to `true` when [availablePercent] is less than or equal to 10.0%.
  bool get isLowOnSpace {
    if (thresholdBytes != null) {
      return availableBytes <= thresholdBytes!;
    }
    return availablePercent <= 10.0;
  }

  /// Formatted total capacity string using Decimal units (e.g. "512.00 GB").
  String get totalFormatted => ByteFormatter.format(totalBytes);

  /// Formatted available capacity string using Decimal units (e.g. "124.50 GB").
  String get availableFormatted => ByteFormatter.format(availableBytes);

  /// Formatted used space string using Decimal units (e.g. "387.50 GB").
  String get usedFormatted => ByteFormatter.format(usedBytes);

  /// Formatted free space string if available.
  String? get freeFormatted => freeBytes != null ? ByteFormatter.format(freeBytes!) : null;

  // --- Numeric Unit Getters ---

  /// Total capacity in the given [unit].
  double totalIn(StorageUnit unit) => totalBytes.toStorageUnit(unit);

  /// Available space in the given [unit].
  double availableIn(StorageUnit unit) => availableBytes.toStorageUnit(unit);

  /// Used space in the given [unit].
  double usedIn(StorageUnit unit) => usedBytes.toStorageUnit(unit);

  /// Raw free space in the given [unit], if available.
  double? freeIn(StorageUnit unit) => freeBytes?.toStorageUnit(unit);

  /// Total capacity in Kilobytes (Decimal).
  double get totalKB => totalBytes.toKB;

  /// Available space in Kilobytes (Decimal).
  double get availableKB => availableBytes.toKB;

  /// Used space in Kilobytes (Decimal).
  double get usedKB => usedBytes.toKB;

  /// Raw free space in Kilobytes (Decimal), if available.
  double? get freeKB => freeBytes?.toKB;

  /// Total capacity in Megabytes (Decimal).
  double get totalMB => totalBytes.toMB;

  /// Available space in Megabytes (Decimal).
  double get availableMB => availableBytes.toMB;

  /// Used space in Megabytes (Decimal).
  double get usedMB => usedBytes.toMB;

  /// Raw free space in Megabytes (Decimal), if available.
  double? get freeMB => freeBytes?.toMB;

  /// Total capacity in Gigabytes (Decimal).
  double get totalGB => totalBytes.toGB;

  /// Available space in Gigabytes (Decimal).
  double get availableGB => availableBytes.toGB;

  /// Used space in Gigabytes (Decimal).
  double get usedGB => usedBytes.toGB;

  /// Raw free space in Gigabytes (Decimal), if available.
  double? get freeGB => freeBytes?.toGB;

  /// Total capacity in Terabytes (Decimal).
  double get totalTB => totalBytes.toTB;

  /// Available space in Terabytes (Decimal).
  double get availableTB => availableBytes.toTB;

  /// Used space in Terabytes (Decimal).
  double get usedTB => usedBytes.toTB;

  /// Raw free space in Terabytes (Decimal), if available.
  double? get freeTB => freeBytes?.toTB;

  /// Total capacity in Mebibytes (Binary).
  double get totalMiB => totalBytes.toMiB;

  /// Available space in Mebibytes (Binary).
  double get availableMiB => availableBytes.toMiB;

  /// Used space in Mebibytes (Binary).
  double get usedMiB => usedBytes.toMiB;

  /// Raw free space in Mebibytes (Binary), if available.
  double? get freeMiB => freeBytes?.toMiB;

  /// Total capacity in Gibibytes (Binary).
  double get totalGiB => totalBytes.toGiB;

  /// Available space in Gibibytes (Binary).
  double get availableGiB => availableBytes.toGiB;

  /// Used space in Gibibytes (Binary).
  double get usedGiB => usedBytes.toGiB;

  /// Raw free space in Gibibytes (Binary), if available.
  double? get freeGiB => freeBytes?.toGiB;

  /// Returns custom formatted representations with chosen [ByteUnitFormat] and [fractionDigits].
  String formatTotal({ByteUnitFormat format = ByteUnitFormat.decimal, int fractionDigits = 2}) =>
      ByteFormatter.format(totalBytes, format: format, fractionDigits: fractionDigits);

  String formatAvailable({ByteUnitFormat format = ByteUnitFormat.decimal, int fractionDigits = 2}) =>
      ByteFormatter.format(availableBytes, format: format, fractionDigits: fractionDigits);

  String formatUsed({ByteUnitFormat format = ByteUnitFormat.decimal, int fractionDigits = 2}) =>
      ByteFormatter.format(usedBytes, format: format, fractionDigits: fractionDigits);

  /// Creates a copy of this [StorageSpace] with specified fields replaced.
  StorageSpace copyWith({
    int? totalBytes,
    int? availableBytes,
    int? usedBytes,
    int? freeBytes,
    int? thresholdBytes,
  }) {
    return StorageSpace(
      totalBytes: totalBytes ?? this.totalBytes,
      availableBytes: availableBytes ?? this.availableBytes,
      usedBytes: usedBytes ?? this.usedBytes,
      freeBytes: freeBytes ?? this.freeBytes,
      thresholdBytes: thresholdBytes ?? this.thresholdBytes,
    );
  }

  /// Deserializes a [StorageSpace] from a map.
  factory StorageSpace.fromMap(Map<dynamic, dynamic> map) {
    final total = (map['totalBytes'] as num?)?.toInt() ?? 0;
    final available = (map['availableBytes'] as num?)?.toInt() ?? 0;
    final used = (map['usedBytes'] as num?)?.toInt();
    final free = (map['freeBytes'] as num?)?.toInt();
    final threshold = (map['thresholdBytes'] as num?)?.toInt();

    return StorageSpace(
      totalBytes: total,
      availableBytes: available,
      usedBytes: used,
      freeBytes: free,
      thresholdBytes: threshold,
    );
  }

  /// Serializes this [StorageSpace] into a map.
  Map<String, dynamic> toMap() {
    return {
      'totalBytes': totalBytes,
      'availableBytes': availableBytes,
      'usedBytes': usedBytes,
      if (freeBytes != null) 'freeBytes': freeBytes,
      if (thresholdBytes != null) 'thresholdBytes': thresholdBytes,
      'usedPercent': usedPercent,
      'availablePercent': availablePercent,
      'isLowOnSpace': isLowOnSpace,
      'totalFormatted': totalFormatted,
      'availableFormatted': availableFormatted,
      'usedFormatted': usedFormatted,
    };
  }

  @override
  String toString() =>
      'StorageSpace(total: $totalFormatted, available: $availableFormatted, used: $usedFormatted, ${usedPercent.toStringAsFixed(1)}% used, low: $isLowOnSpace)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageSpace &&
          runtimeType == other.runtimeType &&
          totalBytes == other.totalBytes &&
          availableBytes == other.availableBytes &&
          usedBytes == other.usedBytes &&
          freeBytes == other.freeBytes &&
          thresholdBytes == other.thresholdBytes;

  @override
  int get hashCode =>
      totalBytes.hashCode ^
      availableBytes.hashCode ^
      usedBytes.hashCode ^
      freeBytes.hashCode ^
      thresholdBytes.hashCode;
}
