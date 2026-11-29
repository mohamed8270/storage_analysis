import 'dart:math' as math;

/// Unit convention for formatting byte sizes.
enum ByteUnitFormat {
  /// Decimal / Metric (SI) units where 1 KB = 1,000 Bytes, 1 MB = 1,000,000 Bytes, etc.
  decimal,

  /// Binary (IEC) units where 1 KiB = 1,024 Bytes, 1 MiB = 1,048,576 Bytes, etc.
  binary,
}

/// Helper class for converting and formatting raw byte amounts into human-readable strings.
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

  /// Converts bytes to Gigabytes (Decimal: 1 GB = 10^9 bytes).
  static double toGigabytes(int bytes) => bytes / 1000000000.0;

  /// Converts bytes to Gibibytes (Binary: 1 GiB = 2^30 bytes).
  static double toGibibytes(int bytes) => bytes / 1073741824.0;

  /// Converts bytes to Megabytes (Decimal: 1 MB = 10^6 bytes).
  static double toMegabytes(int bytes) => bytes / 1000000.0;

  /// Converts bytes to Mebibytes (Binary: 1 MiB = 2^20 bytes).
  static double toMebibytes(int bytes) => bytes / 1048576.0;
}

/// Convenient extension on [int] to format bytes directly.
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
}
