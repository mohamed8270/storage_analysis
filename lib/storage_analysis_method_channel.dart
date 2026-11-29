import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/models/models.dart';
import 'storage_analysis_platform_interface.dart';

/// An implementation of [StorageAnalysisPlatform] that uses method channels.
class MethodChannelStorageAnalysis extends StorageAnalysisPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('storage_analysis');

  @override
  Future<StorageSpace> getStorageSpace({String? path, int? lowOnSpaceThreshold}) async {
    final result = await methodChannel.invokeMapMethod<String, dynamic>(
      'getStorageSpace',
      <String, dynamic>{
        'path': ?path,
        'lowOnSpaceThreshold': ?lowOnSpaceThreshold,
      },
    );

    if (result == null) {
      throw PlatformException(
        code: 'STORAGE_SPACE_ERROR',
        message: 'Failed to retrieve storage space from native platform.',
      );
    }

    final space = StorageSpace.fromMap(result);
    if (lowOnSpaceThreshold != null && space.thresholdBytes == null) {
      return space.copyWith(thresholdBytes: lowOnSpaceThreshold);
    }
    return space;
  }

  @override
  Future<List<StorageDrive>> getDrives({int? lowOnSpaceThreshold}) async {
    final result = await methodChannel.invokeListMethod<dynamic>(
      'getDrives',
      <String, dynamic>{
        'lowOnSpaceThreshold': ?lowOnSpaceThreshold,
      },
    );

    if (result == null) {
      return const <StorageDrive>[];
    }

    return result.map<StorageDrive>((item) {
      if (item is Map) {
        final drive = StorageDrive.fromMap(item);
        if (lowOnSpaceThreshold != null && drive.space.thresholdBytes == null) {
          return drive.copyWith(
            space: drive.space.copyWith(thresholdBytes: lowOnSpaceThreshold),
          );
        }
        return drive;
      }
      throw PlatformException(
        code: 'PARSE_ERROR',
        message: 'Invalid drive item returned from platform: $item',
      );
    }).toList();
  }

  @override
  Future<StorageSpace?> getDriveSpace(String mountPath, {int? lowOnSpaceThreshold}) async {
    final result = await methodChannel.invokeMapMethod<String, dynamic>(
      'getDriveSpace',
      <String, dynamic>{
        'mountPath': mountPath,
        'lowOnSpaceThreshold': ?lowOnSpaceThreshold,
      },
    );

    if (result == null) return null;

    final space = StorageSpace.fromMap(result);
    if (lowOnSpaceThreshold != null && space.thresholdBytes == null) {
      return space.copyWith(thresholdBytes: lowOnSpaceThreshold);
    }
    return space;
  }

  @override
  Future<AppStorageUsage> getAppStorage() async {
    final result = await methodChannel.invokeMapMethod<String, dynamic>('getAppStorage');
    if (result == null) {
      return const AppStorageUsage(appSize: 0, dataSize: 0, cacheSize: 0, totalBytes: 0);
    }
    return AppStorageUsage.fromMap(result);
  }

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
