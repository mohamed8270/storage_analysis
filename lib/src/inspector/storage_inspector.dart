import '../models/models.dart';
import 'storage_inspector_io.dart'
    if (dart.library.js_interop) 'storage_inspector_web.dart';

/// High-performance directory inspection and file analysis engine.
///
/// Designed to analyze disk space consumption, aggregate file categories,
/// locate space hogs, find duplicates, and surface [StorageFileCandidate] items
/// ready for user selection and cloud backup migration.
class StorageInspector {
  const StorageInspector._();

  /// Asynchronously streams storage inspection progress while scanning a directory tree.
  ///
  /// Emits updates periodically containing total files scanned, cumulative bytes,
  /// category breakdowns, and discovered [StorageFileCandidate] files exceeding [minSizeToFlag].
  ///
  /// Safe against permission errors, restricted folders, and unreadable files.
  static Stream<StorageScanProgress> inspectDirectory({
    required String directoryPath,
    bool recursive = true,
    int minSizeToFlag = 10 * 1024 * 1024, // 10 MB default
    int maxCandidates = 100,
    Set<FileCategory>? filterCategories,
    bool followLinks = false,
  }) {
    return StorageInspectorPlatform.inspectDirectory(
      directoryPath: directoryPath,
      recursive: recursive,
      minSizeToFlag: minSizeToFlag,
      maxCandidates: maxCandidates,
      filterCategories: filterCategories,
      followLinks: followLinks,
    );
  }

  /// Fast query to locate the top [count] largest files exceeding [minSizeInBytes] in a directory.
  static Future<List<StorageFileCandidate>> getLargestFiles({
    required String directoryPath,
    int count = 20,
    int minSizeInBytes = 10 * 1024 * 1024,
    bool recursive = true,
  }) {
    return StorageInspectorPlatform.getLargestFiles(
      directoryPath: directoryPath,
      count: count,
      minSizeInBytes: minSizeInBytes,
      recursive: recursive,
    );
  }

  /// Fast query to compute cumulative byte size consumed per [FileCategory] in a directory.
  static Future<Map<FileCategory, int>> getCategoryBreakdown({
    required String directoryPath,
    bool recursive = true,
  }) {
    return StorageInspectorPlatform.getCategoryBreakdown(
      directoryPath: directoryPath,
      recursive: recursive,
    );
  }

  /// Recursively computes total size, file count, and folder count of a directory.
  static Future<DirectorySize> getDirectorySize({
    required String directoryPath,
    bool recursive = true,
  }) {
    return StorageInspectorPlatform.getDirectorySize(
      directoryPath: directoryPath,
      recursive: recursive,
    );
  }

  /// Locates duplicate files in a directory using two-phase chunked comparison.
  ///
  /// Returns a list of [DuplicateGroup]s ordered by wasted byte size descending.
  static Future<List<DuplicateGroup>> findDuplicates({
    required String directoryPath,
    int minSizeInBytes = 1024,
    bool recursive = true,
  }) {
    return StorageInspectorPlatform.findDuplicates(
      directoryPath: directoryPath,
      minSizeInBytes: minSizeInBytes,
      recursive: recursive,
    );
  }

  /// Safely removes a local candidate file. Returns true if deletion succeeded.
  static Future<bool> deleteCandidate(StorageFileCandidate candidate) {
    return StorageInspectorPlatform.deleteCandidate(candidate);
  }
}
