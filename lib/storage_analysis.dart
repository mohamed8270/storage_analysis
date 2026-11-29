import 'src/inspector/storage_inspector.dart';
import 'src/models/models.dart';
import 'storage_analysis_platform_interface.dart';

export 'src/inspector/storage_inspector.dart';
export 'src/models/models.dart';
export 'src/utils/byte_formatter.dart';

/// The primary entry point for querying storage space, enumerating disk drives,
/// inspecting file usage, and discovering cloud migration candidates.
class StorageAnalysis {
  /// Returns capacity, available space, and usage metrics for the device or an optional [path].
  ///
  /// On Desktop, defaults to the primary system root drive (e.g. `C:\` or `/`).
  /// On Mobile, defaults to internal app/system storage.
  /// On Web, queries the origin's HTML5 storage quota (`navigator.storage.estimate()`).
  ///
  /// Specify [lowOnSpaceThreshold] in bytes to customize when [StorageSpace.isLowOnSpace] triggers.
  static Future<StorageSpace> getStorageSpace({String? path, int? lowOnSpaceThreshold}) {
    return StorageAnalysisPlatform.instance.getStorageSpace(
      path: path,
      lowOnSpaceThreshold: lowOnSpaceThreshold,
    );
  }

  /// Enumerates all mounted disk drives, volumes, or partitions.
  ///
  /// - **Windows / macOS / Linux**: Enumerates physical and logical drives (internal SSDs/HDDs,
  ///   removable USB drives, external disks, network shares, optical media).
  /// - **Android**: Enumerates internal flash storage, physical SD cards, and USB OTG drives.
  /// - **iOS**: Returns the primary application/device volume with Apple APFS purgeable cache support.
  /// - **Web**: Returns the browser's origin storage sandbox.
  static Future<List<StorageDrive>> getDrives({int? lowOnSpaceThreshold}) {
    return StorageAnalysisPlatform.instance.getDrives(
      lowOnSpaceThreshold: lowOnSpaceThreshold,
    );
  }

  /// Returns storage space metrics for a specific drive identified by its [mountPath].
  static Future<StorageSpace?> getDriveSpace(String mountPath, {int? lowOnSpaceThreshold}) {
    return StorageAnalysisPlatform.instance.getDriveSpace(
      mountPath,
      lowOnSpaceThreshold: lowOnSpaceThreshold,
    );
  }

  /// Asynchronously streams directory inspection progress while scanning files.
  ///
  /// Discovers large files exceeding [minSizeToFlag] and categorizes them
  /// (Videos, Photos, Documents, Archives, Code) into selectable [StorageFileCandidate] items.
  static Stream<StorageScanProgress> inspectDirectory({
    required String directoryPath,
    bool recursive = true,
    int minSizeToFlag = 10 * 1024 * 1024,
    int maxCandidates = 100,
    Set<FileCategory>? filterCategories,
    bool followLinks = false,
  }) {
    return StorageInspector.inspectDirectory(
      directoryPath: directoryPath,
      recursive: recursive,
      minSizeToFlag: minSizeToFlag,
      maxCandidates: maxCandidates,
      filterCategories: filterCategories,
      followLinks: followLinks,
    );
  }

  /// Finds the top [count] largest files exceeding [minSizeInBytes] in a directory.
  static Future<List<StorageFileCandidate>> getLargestFiles({
    required String directoryPath,
    int count = 20,
    int minSizeInBytes = 10 * 1024 * 1024,
    bool recursive = true,
  }) {
    return StorageInspector.getLargestFiles(
      directoryPath: directoryPath,
      count: count,
      minSizeInBytes: minSizeInBytes,
      recursive: recursive,
    );
  }

  /// Computes cumulative byte size consumed per [FileCategory] in a directory.
  static Future<Map<FileCategory, int>> getCategoryBreakdown({
    required String directoryPath,
    bool recursive = true,
  }) {
    return StorageInspector.getCategoryBreakdown(
      directoryPath: directoryPath,
      recursive: recursive,
    );
  }

  /// Returns underlying platform and OS version information.
  static Future<String?> getPlatformVersion() {
    return StorageAnalysisPlatform.instance.getPlatformVersion();
  }

  // --- Instance methods for backward compatibility or DI ---

  /// Instance method version of [getStorageSpace].
  Future<StorageSpace> checkStorageSpace({String? path, int? lowOnSpaceThreshold}) =>
      getStorageSpace(path: path, lowOnSpaceThreshold: lowOnSpaceThreshold);

  /// Instance method version of [getDrives].
  Future<List<StorageDrive>> listDrives({int? lowOnSpaceThreshold}) =>
      getDrives(lowOnSpaceThreshold: lowOnSpaceThreshold);

  /// Instance method version of [getPlatformVersion].
  Future<String?> checkPlatformVersion() => getPlatformVersion();
}
