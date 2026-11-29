import 'dart:js_interop';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:web/web.dart' as web;

import 'src/models/models.dart';
import 'storage_analysis_platform_interface.dart';

/// A web implementation of the [StorageAnalysisPlatform] interface.
class StorageAnalysisWeb extends StorageAnalysisPlatform {
  /// Constructs a [StorageAnalysisWeb].
  StorageAnalysisWeb();

  /// Registers this class as the default instance of [StorageAnalysisPlatform].
  static void registerWith(Registrar registrar) {
    StorageAnalysisPlatform.instance = StorageAnalysisWeb();
  }

  @override
  Future<String?> getPlatformVersion() async {
    return 'Web (${web.window.navigator.userAgent})';
  }

  @override
  Future<StorageSpace> getStorageSpace({String? path, int? lowOnSpaceThreshold}) async {
    try {
      final storage = web.window.navigator.storage;
      final estimate = await storage.estimate().toDart;
      final total = estimate.quota;
      final used = estimate.usage;
      final available = (total >= used) ? (total - used) : 0;

      return StorageSpace(
        totalBytes: total,
        availableBytes: available,
        usedBytes: used,
        thresholdBytes: lowOnSpaceThreshold,
      );
    } catch (_) {
      return StorageSpace(
        totalBytes: 0,
        availableBytes: 0,
        usedBytes: 0,
        thresholdBytes: lowOnSpaceThreshold,
      );
    }
  }

  @override
  Future<List<StorageDrive>> getDrives({int? lowOnSpaceThreshold}) async {
    final space = await getStorageSpace(lowOnSpaceThreshold: lowOnSpaceThreshold);
    final origin = web.window.location.origin;

    return [
      StorageDrive(
        name: 'Browser Storage Sandbox ($origin)',
        mountPath: origin,
        driveType: DriveType.fixed,
        fileSystem: 'Web Storage / IndexedDB / OPFS',
        isRemovable: false,
        isReadOnly: false,
        isPrimary: true,
        space: space,
      ),
    ];
  }

  @override
  Future<StorageSpace?> getDriveSpace(String mountPath, {int? lowOnSpaceThreshold}) async {
    return getStorageSpace(lowOnSpaceThreshold: lowOnSpaceThreshold);
  }

  @override
  Future<AppStorageUsage> getAppStorage() async {
    try {
      final storage = web.window.navigator.storage;
      final estimate = await storage.estimate().toDart;
      final used = estimate.usage;

      return AppStorageUsage(
        appSize: 0,
        dataSize: used,
        cacheSize: 0,
        totalBytes: used,
      );
    } catch (_) {
      return const AppStorageUsage(
        appSize: 0,
        dataSize: 0,
        cacheSize: 0,
        totalBytes: 0,
      );
    }
  }
}
