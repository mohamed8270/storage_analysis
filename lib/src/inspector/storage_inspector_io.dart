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

    var lastEmitTime = DateTime.now();

    try {
      final lister = dir.list(
        recursive: recursive,
        followLinks: followLinks,
      );

      await for (final entity in lister.handleError((dynamic error) {
        // Silently skip restricted or unreadable paths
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
          } catch (_) {}
        }
      }
    } catch (_) {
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

  /// Fast query to aggregate category breakdown by bytes.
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

  /// Recursively computes total size, file count, and folder count of a directory.
  static Future<DirectorySize> getDirectorySize({
    required String directoryPath,
    bool recursive = true,
  }) async {
    final dir = Directory(directoryPath);
    if (!dir.existsSync()) {
      return DirectorySize(path: directoryPath, totalBytes: 0, fileCount: 0, directoryCount: 0);
    }

    int totalBytes = 0;
    int fileCount = 0;
    int directoryCount = 0;

    try {
      await for (final entity in dir.list(recursive: recursive, followLinks: false).handleError((_) {})) {
        if (entity is File) {
          fileCount++;
          try {
            totalBytes += await entity.length();
          } catch (_) {}
        } else if (entity is Directory) {
          directoryCount++;
        }
      }
    } catch (_) {}

    return DirectorySize(
      path: directoryPath,
      totalBytes: totalBytes,
      fileCount: fileCount,
      directoryCount: directoryCount,
    );
  }

  /// Discovers duplicate files in a directory using two-phase chunked comparison.
  static Future<List<DuplicateGroup>> findDuplicates({
    required String directoryPath,
    int minSizeInBytes = 1024, // 1 KB min
    bool recursive = true,
  }) async {
    final dir = Directory(directoryPath);
    if (!dir.existsSync()) return const [];

    // Phase 1: Group files by exact byte size
    final Map<int, List<File>> sizeBuckets = {};

    try {
      await for (final entity in dir.list(recursive: recursive, followLinks: false).handleError((_) {})) {
        if (entity is File) {
          try {
            final len = await entity.length();
            if (len >= minSizeInBytes) {
              sizeBuckets.putIfAbsent(len, () => []).add(entity);
            }
          } catch (_) {}
        }
      }
    } catch (_) {}

    final candidateBuckets = sizeBuckets.entries.where((e) => e.value.length > 1);
    final List<DuplicateGroup> duplicateGroups = [];

    // Phase 2: Sample first 4KB header comparison
    for (final entry in candidateBuckets) {
      final size = entry.key;
      final files = entry.value;

      final Map<String, List<File>> sampleBuckets = {};

      for (final file in files) {
        try {
          final sampleBytes = await _readFileSample(file, 4096);
          final sampleKey = sampleBytes.join(',');
          sampleBuckets.putIfAbsent(sampleKey, () => []).add(file);
        } catch (_) {}
      }

      // Phase 3: Deep content comparison for matching headers
      for (final sampleGroup in sampleBuckets.values.where((g) => g.length > 1)) {
        if (size <= 4096) {
          final candidateModels = await Future.wait(sampleGroup.map(_toCandidate));
          duplicateGroups.add(DuplicateGroup(fileSize: size, files: candidateModels));
        } else {
          final List<List<File>> verifiedClusters = [];
          for (final file in sampleGroup) {
            bool matched = false;
            for (final cluster in verifiedClusters) {
              if (await _areFilesIdentical(cluster.first, file, size)) {
                cluster.add(file);
                matched = true;
                break;
              }
            }
            if (!matched) {
              verifiedClusters.add([file]);
            }
          }

          for (final verified in verifiedClusters.where((c) => c.length > 1)) {
            final candidateModels = await Future.wait(verified.map(_toCandidate));
            duplicateGroups.add(DuplicateGroup(fileSize: size, files: candidateModels));
          }
        }
      }
    }

    duplicateGroups.sort((a, b) => b.wastedBytes.compareTo(a.wastedBytes));
    return duplicateGroups;
  }

  /// Deletes a local candidate file. Returns true if successfully removed.
  static Future<bool> deleteCandidate(StorageFileCandidate candidate) async {
    try {
      final file = File(candidate.path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<List<int>> _readFileSample(File file, int bytesCount) async {
    final raf = await file.open(mode: FileMode.read);
    try {
      return await raf.read(bytesCount);
    } finally {
      await raf.close();
    }
  }

  static Future<bool> _areFilesIdentical(File a, File b, int totalSize) async {
    final rafA = await a.open(mode: FileMode.read);
    final rafB = await b.open(mode: FileMode.read);
    try {
      const chunkSize = 64 * 1024; // 64 KB chunk comparison
      int remaining = totalSize;
      while (remaining > 0) {
        final toRead = remaining > chunkSize ? chunkSize : remaining;
        final bytesA = await rafA.read(toRead);
        final bytesB = await rafB.read(toRead);
        if (bytesA.length != bytesB.length) return false;
        for (int i = 0; i < bytesA.length; i++) {
          if (bytesA[i] != bytesB[i]) return false;
        }
        remaining -= toRead;
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      await rafA.close();
      await rafB.close();
    }
  }

  static Future<StorageFileCandidate> _toCandidate(File file) async {
    final stat = await file.stat();
    final fileName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => file.path)
        : file.path;
    final dotIdx = fileName.lastIndexOf('.');
    final ext = dotIdx != -1 ? fileName.substring(dotIdx) : '';
    return StorageFileCandidate(
      path: file.path,
      name: fileName,
      sizeInBytes: stat.size,
      lastModified: stat.modified,
      extension: ext,
      category: FileCategory.fromExtension(ext),
      isSelected: false,
    );
  }
}
