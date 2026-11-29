import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'src/models/models.dart';
import 'storage_analysis_method_channel.dart';

/// The common platform interface contract for [StorageAnalysis].
abstract class StorageAnalysisPlatform extends PlatformInterface {
  /// Constructs a StorageAnalysisPlatform.
  StorageAnalysisPlatform() : super(token: _token);

  static final Object _token = Object();

  static StorageAnalysisPlatform _instance = MethodChannelStorageAnalysis();

  /// The default instance of [StorageAnalysisPlatform] to use.
  static StorageAnalysisPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [StorageAnalysisPlatform] when
  /// they register themselves.
  static set instance(StorageAnalysisPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Returns storage space metrics (total, available, used) for the primary storage
  /// or for an optional specific [path].
  Future<StorageSpace> getStorageSpace({String? path, int? lowOnSpaceThreshold}) {
    throw UnimplementedError('getStorageSpace() has not been implemented.');
  }

  /// Enumerates all accessible storage drives, partitions, or mounted volumes.
  Future<List<StorageDrive>> getDrives({int? lowOnSpaceThreshold}) {
    throw UnimplementedError('getDrives() has not been implemented.');
  }

  /// Returns storage metrics for a specific drive identified by its [mountPath].
  Future<StorageSpace?> getDriveSpace(String mountPath, {int? lowOnSpaceThreshold}) {
    throw UnimplementedError('getDriveSpace() has not been implemented.');
  }

  /// Queries storage footprint consumed specifically by this application (app, data, cache).
  Future<AppStorageUsage> getAppStorage() {
    throw UnimplementedError('getAppStorage() has not been implemented.');
  }

  /// Returns a string describing the underlying operating system and version.
  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
