import 'dart:async';
import 'dart:io';

import '../models/models.dart';

/// Native I/O implementation of the storage inspector for desktop and mobile platforms.
class StorageInspectorPlatform {
  /// Asynchronously streams storage inspection progress while scanning a directory tree.
  static Stream<StorageScanProgress> inspectDirectory({
    required String directoryPath,
    bool recursive = true,
    int minSizeToFlag = 10 * 1024 * 1024, // 10 MB default
    int maxCandidates = 100,
    Set<FileCategory>? filterCategories,
    bool followLinks = false,
  }) {
    final controller = StreamController<StorageScanProgress>();

    // Run scanning in asynchronous microtasks / event loop
    _runScan(
      controller: controller,
      directoryPath: directoryPath,
      recursive: recursive,
      minSizeToFlag: minSizeToFlag,
      maxCandidates: maxCandidates,
      filterCategories: filterCategories,
      followLinks: followLinks,
    );

    return controller.stream;
  }

  static Future<void> _runScan({
    required StreamController<StorageScanProgress> controller,
    required String directoryPath,
    required bool recursive,
    required int minSizeToFlag,
    required int maxCandidates,
    required Set<FileCategory>? filterCategories,
    required bool followLinks,
  }) async {
    final dir = Directory(directoryPath);
    if (!dir.existsSync()) {
      controller.add(
        const StorageScanProgress(
          filesScannedCount: 0,
          totalBytesScanned: 0,
          isCompleted: true,
          candidates: [],
          categoryBreakdown: {},
          categoryCount: {},
        ),
      );
      await controller.close();
      return;
    }

    int filesScanned = 0;
    int totalBytesScanned = 0;
    final Map<FileCategory, int> categoryBytes = {};
    final Map<FileCategory, int> categoryCount = {};
    final List<StorageFileCandidate> candidates = [];

    // Periodic emitter throttling
    var lastEmitTime = DateTime.now();

    try {
      final lister = dir.list(
        recursive: recursive,
        followLinks: followLinks,
      );

      await for (final entity in lister.handleError((dynamic error) {
        // Silently skip inaccessible or permission-restricted folders
      })) {
        if (controller.isClosed) return;

        if (entity is File) {
          try {
            final stat = await entity.stat();
            final size = stat.size;
            final fileName = entity.uri.pathSegments.isNotEmpty
                ? entity.uri.pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => entity.path)
                : entity.path;

            final dotIndex = fileName.lastIndexOf('.');
            final extension = (dotIndex != -1) ? fileName.substring(dotIndex) : '';
            final category = FileCategory.fromExtension(extension);

            filesScanned++;
            totalBytesScanned += size;
            categoryBytes[category] = (categoryBytes[category] ?? 0) + size;
            categoryCount[category] = (categoryCount[category] ?? 0) + 1;

            final matchesCategory = filterCategories == null || filterCategories.contains(category);

            if (matchesCategory && size >= minSizeToFlag) {
              final candidate = StorageFileCandidate(
                path: entity.path,
                name: fileName,
                sizeInBytes: size,
                lastModified: stat.modified,
                extension: extension,
                category: category,
                isSelected: false,
              );
              candidates.add(candidate);
              // Maintain sorted top candidates
              candidates.sort((a, b) => b.sizeInBytes.compareTo(a.sizeInBytes));
              if (candidates.length > maxCandidates) {
                candidates.removeLast();
              }
            }

            final now = DateTime.now();
            if (now.difference(lastEmitTime).inMilliseconds >= 150) {
              lastEmitTime = now;
              controller.add(
                StorageScanProgress(
                  filesScannedCount: filesScanned,
                  totalBytesScanned: totalBytesScanned,
                  currentPath: entity.path,
                  isCompleted: false,
                  candidates: List.unmodifiable(candidates),
                  categoryBreakdown: Map.unmodifiable(categoryBytes),
                  categoryCount: Map.unmodifiable(categoryCount),
                ),
              );
            }
          } catch (_) {
            // Ignore single file read errors (e.g. locked files)
          }
        }
      }
    } catch (_) {
      // Catch overall listing failure
    } finally {
      if (!controller.isClosed) {
        controller.add(
          StorageScanProgress(
            filesScannedCount: filesScanned,
            totalBytesScanned: totalBytesScanned,
            currentPath: null,
            isCompleted: true,
            candidates: List.unmodifiable(candidates),
            categoryBreakdown: Map.unmodifiable(categoryBytes),
            categoryCount: Map.unmodifiable(categoryCount),
          ),
        );
        await controller.close();
      }
    }
  }

  /// Fast one-shot query to locate the top largest files in a directory.
  static Future<List<StorageFileCandidate>> getLargestFiles({
    required String directoryPath,
    int count = 20,
    int minSizeInBytes = 10 * 1024 * 1024,
    bool recursive = true,
  }) async {
    final progress = await inspectDirectory(
      directoryPath: directoryPath,
      recursive: recursive,
      minSizeToFlag: minSizeInBytes,
      maxCandidates: count,
    ).last;

    return progress.candidates;
  }

  /// Fast one-shot query to aggregate category breakdown by bytes.
  static Future<Map<FileCategory, int>> getCategoryBreakdown({
    required String directoryPath,
    bool recursive = true,
  }) async {
    final progress = await inspectDirectory(
      directoryPath: directoryPath,
      recursive: recursive,
      minSizeToFlag: 0,
      maxCandidates: 0,
    ).last;

    return progress.categoryBreakdown;
  }
}
