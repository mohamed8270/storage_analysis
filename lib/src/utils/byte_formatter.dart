import 'dart:math' as math;

/// Unit convention for formatting byte sizes as human-readable strings.
enum ByteUnitFormat {
  /// Decimal / Metric (SI) units where 1 KB = 1,000 Bytes, 1 MB = 1,000,000 Bytes, etc.
  decimal,

  /// Binary (IEC) units where 1 KiB = 1,024 Bytes, 1 MiB = 1,048,576 Bytes, etc.
  binary,
}

/// Standard storage size units for numeric conversions.
enum StorageUnit {
  /// Raw bytes (1 B).
  bytes(1.0),

  /// Kilobytes (Decimal: 1,000 bytes).
  kb(1000.0),

  /// Megabytes (Decimal: 1,000,000 bytes).
  mb(1000000.0),

  /// Gigabytes (Decimal: 1,000,000,000 bytes).
  gb(1000000000.0),

  /// Terabytes (Decimal: 1,000,000,000,000 bytes).
  tb(1000000000000.0),

  /// Kibibytes (Binary: 1,024 bytes).
  kib(1024.0),

  /// Mebibytes (Binary: 1,048,576 bytes).
  mib(1048576.0),

  /// Gibibytes (Binary: 1,073,741,824 bytes).
  gib(1073741824.0),

  /// Tebibytes (Binary: 1,099,511,627,776 bytes).
  tib(1099511627776.0);

  /// Number of bytes represented by a single unit.
  final double bytesPerUnit;

  const StorageUnit(this.bytesPerUnit);
}

/// Helper class for converting and formatting raw byte amounts into strings or numeric units.
class ByteFormatter {
  const ByteFormatter._();

  static const List<String> _siUnits = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB'];
  static const List<String> _iecUnits = ['B', 'KiB', 'MiB', 'GiB', 'TiB', 'PiB', 'EiB'];

  /// Formats [bytes] into a human-readable string.
  ///
  /// Examples:
  /// - `ByteFormatter.format(1500000000)` -> `"1.50 GB"` (Decimal)
  /// - `ByteFormatter.format(1500000000, format: ByteUnitFormat.binary)` -> `"1.40 GiB"`
  /// - `ByteFormatter.format(0)` -> `"0 B"`
  static String format(
    int bytes, {
    ByteUnitFormat format = ByteUnitFormat.decimal,
    int fractionDigits = 2,
  }) {
    if (bytes <= 0) return '0 B';

    final isBinary = format == ByteUnitFormat.binary;
    final base = isBinary ? 1024.0 : 1000.0;
    final units = isBinary ? _iecUnits : _siUnits;

    final exponent = (math.log(bytes) / math.log(base)).floor();
    final unitIndex = exponent.clamp(0, units.length - 1);

    if (unitIndex == 0) {
      return '$bytes B';
    }

    final value = bytes / math.pow(base, unitIndex);
    return '${value.toStringAsFixed(fractionDigits)} ${units[unitIndex]}';
  }

  /// Converts [bytes] to a numeric value in the specified [unit].
  static double convert(int bytes, StorageUnit unit) {
    if (bytes <= 0) return 0.0;
    return bytes / unit.bytesPerUnit;
  }

  /// Converts bytes to Kilobytes (Decimal: 1 KB = 10^3 bytes).
  static double toKilobytes(int bytes) => convert(bytes, StorageUnit.kb);

  /// Converts bytes to Kibibytes (Binary: 1 KiB = 2^10 bytes).
  static double toKibibytes(int bytes) => convert(bytes, StorageUnit.kib);

  /// Converts bytes to Megabytes (Decimal: 1 MB = 10^6 bytes).
  static double toMegabytes(int bytes) => convert(bytes, StorageUnit.mb);

  /// Converts bytes to Mebibytes (Binary: 1 MiB = 2^20 bytes).
  static double toMebibytes(int bytes) => convert(bytes, StorageUnit.mib);

  /// Converts bytes to Gigabytes (Decimal: 1 GB = 10^9 bytes).
  static double toGigabytes(int bytes) => convert(bytes, StorageUnit.gb);

  /// Converts bytes to Gibibytes (Binary: 1 GiB = 2^30 bytes).
  static double toGibibytes(int bytes) => convert(bytes, StorageUnit.gib);

  /// Converts bytes to Terabytes (Decimal: 1 TB = 10^12 bytes).
  static double toTerabytes(int bytes) => convert(bytes, StorageUnit.tb);

  /// Converts bytes to Tebibytes (Binary: 1 TiB = 2^40 bytes).
  static double toTebibytes(int bytes) => convert(bytes, StorageUnit.tib);
}

/// Convenient extension on [int] to format or convert byte values directly.
extension StorageByteFormatterExtension on int {
  /// Returns a human-readable formatted byte string.
  String toFormattedBytes({
    ByteUnitFormat format = ByteUnitFormat.decimal,
    int fractionDigits = 2,
  }) {
    return ByteFormatter.format(
      this,
      format: format,
      fractionDigits: fractionDigits,
    );
  }

  /// Converts this byte count to a numeric value in the given [unit].
  double toStorageUnit(StorageUnit unit) => ByteFormatter.convert(this, unit);

  /// Numeric value in Kilobytes (Decimal: 10^3).
  double get toKB => ByteFormatter.toKilobytes(this);

  /// Numeric value in Kibibytes (Binary: 2^10).
  double get toKiB => ByteFormatter.toKibibytes(this);

  /// Numeric value in Megabytes (Decimal: 10^6).
  double get toMB => ByteFormatter.toMegabytes(this);

  /// Numeric value in Mebibytes (Binary: 2^20).
  double get toMiB => ByteFormatter.toMebibytes(this);

  /// Numeric value in Gigabytes (Decimal: 10^9).
  double get toGB => ByteFormatter.toGigabytes(this);

  /// Numeric value in Gibibytes (Binary: 2^30).
  double get toGiB => ByteFormatter.toGibibytes(this);

  /// Numeric value in Terabytes (Decimal: 10^12).
  double get toTB => ByteFormatter.toTerabytes(this);

  /// Numeric value in Tebibytes (Binary: 2^40).
  double get toTiB => ByteFormatter.toTebibytes(this);
}
