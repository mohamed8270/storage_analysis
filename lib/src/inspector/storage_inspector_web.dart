import '../models/models.dart';

/// Web stub implementation of [StorageInspector].
class StorageInspectorPlatform {
  /// Emits a completed progress snapshot indicating web sandbox environment.
  static Stream<StorageScanProgress> inspectDirectory({
    required String directoryPath,
    bool recursive = true,
    int minSizeToFlag = 10 * 1024 * 1024,
    int maxCandidates = 100,
    Set<FileCategory>? filterCategories,
    bool followLinks = false,
  }) async* {
    yield const StorageScanProgress(
      filesScannedCount: 0,
      totalBytesScanned: 0,
      currentPath: null,
      isCompleted: true,
      candidates: [],
      categoryBreakdown: {},
      categoryCount: {},
    );
  }

  /// Returns an empty list on Web sandbox.
  static Future<List<StorageFileCandidate>> getLargestFiles({
    required String directoryPath,
    int count = 20,
    int minSizeInBytes = 10 * 1024 * 1024,
    bool recursive = true,
  }) async {
    return const [];
  }

  /// Returns an empty breakdown on Web sandbox.
  static Future<Map<FileCategory, int>> getCategoryBreakdown({
    required String directoryPath,
    bool recursive = true,
  }) async {
    return const {};
  }

  /// Calculates directory size (returns zero on Web sandbox).
  static Future<DirectorySize> getDirectorySize({
    required String directoryPath,
    bool recursive = true,
  }) async {
    return DirectorySize(
      path: directoryPath,
      totalBytes: 0,
      fileCount: 0,
      directoryCount: 0,
    );
  }

  /// Discovers duplicate files (returns empty on Web sandbox).
  static Future<List<DuplicateGroup>> findDuplicates({
    required String directoryPath,
    int minSizeInBytes = 1024,
    bool recursive = true,
  }) async {
    return const [];
  }

  /// Deletes a file candidate (not supported in Web sandbox).
  static Future<bool> deleteCandidate(StorageFileCandidate candidate) async {
    return false;
  }
}
