import '../utils/byte_formatter.dart';
import 'storage_file_candidate.dart';

/// Represents a cluster of duplicate files sharing identical byte sizes and content.
class DuplicateGroup {
  /// Byte size of each individual file in this duplicate group.
  final int fileSize;

  /// List of duplicate candidate files sharing identical contents.
  final List<StorageFileCandidate> files;

  /// Creates a [DuplicateGroup].
  const DuplicateGroup({
    required this.fileSize,
    required this.files,
  });

  /// Formatted size of a single file in this duplicate cluster (e.g. "45.00 MB").
  String get formattedFileSize => ByteFormatter.format(fileSize);

  /// Number of redundant bytes wasted by having multiple copies of this file.
  ///
  /// Calculated as `fileSize * (files.length - 1)`.
  int get wastedBytes => files.length > 1 ? fileSize * (files.length - 1) : 0;

  /// Formatted representation of reclaimable space if duplicates are removed.
  String get formattedWastedBytes => ByteFormatter.format(wastedBytes);

  // --- Numeric Unit Getters ---

  /// Single file size converted to [unit].
  double fileSizeIn(StorageUnit unit) => fileSize.toStorageUnit(unit);

  /// Wasted reclaimable space converted to [unit].
  double wastedIn(StorageUnit unit) => wastedBytes.toStorageUnit(unit);

  /// Single file size in Kilobytes (Decimal).
  double get fileSizeKB => fileSize.toKB;

  /// Single file size in Megabytes (Decimal).
  double get fileSizeMB => fileSize.toMB;

  /// Single file size in Gigabytes (Decimal).
  double get fileSizeGB => fileSize.toGB;

  /// Single file size in Mebibytes (Binary).
  double get fileSizeMiB => fileSize.toMiB;

  /// Single file size in Gibibytes (Binary).
  double get fileSizeGiB => fileSize.toGiB;

  /// Wasted reclaimable space in Kilobytes (Decimal).
  double get wastedKB => wastedBytes.toKB;

  /// Wasted reclaimable space in Megabytes (Decimal).
  double get wastedMB => wastedBytes.toMB;

  /// Wasted reclaimable space in Gigabytes (Decimal).
  double get wastedGB => wastedBytes.toGB;

  /// Wasted reclaimable space in Mebibytes (Binary).
  double get wastedMiB => wastedBytes.toMiB;

  /// Wasted reclaimable space in Gibibytes (Binary).
  double get wastedGiB => wastedBytes.toGiB;

  /// Deserializes a [DuplicateGroup] from a map.
  factory DuplicateGroup.fromMap(Map<dynamic, dynamic> map) {
    final rawFiles = map['files'] as List<dynamic>? ?? [];
    return DuplicateGroup(
      fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
      files: rawFiles
          .map((f) => StorageFileCandidate.fromMap(f as Map<dynamic, dynamic>))
          .toList(),
    );
  }

  /// Serializes this [DuplicateGroup] into a map.
  Map<String, dynamic> toMap() {
    return {
      'fileSize': fileSize,
      'wastedBytes': wastedBytes,
      'formattedFileSize': formattedFileSize,
      'formattedWastedBytes': formattedWastedBytes,
      'files': files.map((f) => f.toMap()).toList(),
    };
  }

  @override
  String toString() =>
      'DuplicateGroup(size: $formattedFileSize, duplicates: ${files.length}, wasted: $formattedWastedBytes)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DuplicateGroup &&
          runtimeType == other.runtimeType &&
          fileSize == other.fileSize &&
          files.length == other.files.length;

  @override
  int get hashCode => fileSize.hashCode ^ files.length.hashCode;
}
