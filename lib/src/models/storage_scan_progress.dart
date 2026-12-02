import '../utils/byte_formatter.dart';
import 'file_category.dart';
import 'storage_file_candidate.dart';

/// Progress state emitted during background directory or volume scanning.
class StorageScanProgress {
  /// Number of files processed so far.
  final int filesScannedCount;

  /// Aggregate byte size of all scanned files so far.
  final int totalBytesScanned;

  /// Current path being inspected.
  final String? currentPath;

  /// Whether the scan has completed.
  final bool isCompleted;

  /// Discovered candidate files exceeding the scan criteria (e.g. largest files or matching category).
  final List<StorageFileCandidate> candidates;

  /// Total bytes accumulated per [FileCategory].
  final Map<FileCategory, int> categoryBreakdown;

  /// Total count of files accumulated per [FileCategory].
  final Map<FileCategory, int> categoryCount;

  /// Creates a [StorageScanProgress] snapshot.
  const StorageScanProgress({
    required this.filesScannedCount,
    required this.totalBytesScanned,
    this.currentPath,
    this.isCompleted = false,
    this.candidates = const [],
    this.categoryBreakdown = const {},
    this.categoryCount = const {},
  });

  /// Formatted representation of total bytes scanned so far.
  String get formattedBytesScanned => ByteFormatter.format(totalBytesScanned);

  // --- Numeric Unit Getters ---

  /// Total scanned size converted to [unit].
  double scannedIn(StorageUnit unit) => totalBytesScanned.toStorageUnit(unit);

  /// Total scanned size in Kilobytes (Decimal).
  double get scannedKB => totalBytesScanned.toKB;

  /// Total scanned size in Megabytes (Decimal).
  double get scannedMB => totalBytesScanned.toMB;

  /// Total scanned size in Gigabytes (Decimal).
  double get scannedGB => totalBytesScanned.toGB;

  /// Total scanned size in Mebibytes (Binary).
  double get scannedMiB => totalBytesScanned.toMiB;

  /// Total scanned size in Gibibytes (Binary).
  double get scannedGiB => totalBytesScanned.toGiB;

  /// Creates a copy of this progress state with replaced fields.
  StorageScanProgress copyWith({
    int? filesScannedCount,
    int? totalBytesScanned,
    String? currentPath,
    bool? isCompleted,
    List<StorageFileCandidate>? candidates,
    Map<FileCategory, int>? categoryBreakdown,
    Map<FileCategory, int>? categoryCount,
  }) {
    return StorageScanProgress(
      filesScannedCount: filesScannedCount ?? this.filesScannedCount,
      totalBytesScanned: totalBytesScanned ?? this.totalBytesScanned,
      currentPath: currentPath ?? this.currentPath,
      isCompleted: isCompleted ?? this.isCompleted,
      candidates: candidates ?? this.candidates,
      categoryBreakdown: categoryBreakdown ?? this.categoryBreakdown,
      categoryCount: categoryCount ?? this.categoryCount,
    );
  }

  @override
  String toString() =>
      'StorageScanProgress(scanned: $filesScannedCount files ($formattedBytesScanned), completed: $isCompleted, candidates: ${candidates.length})';
}
