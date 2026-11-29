import 'package:flutter_test/flutter_test.dart';
import 'package:storage_analysis/storage_analysis.dart';
import 'package:storage_analysis/storage_analysis_platform_interface.dart';
import 'package:storage_analysis/storage_analysis_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockStorageAnalysisPlatform
    with MockPlatformInterfaceMixin
    implements StorageAnalysisPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('MockOS 1.0');

  @override
  Future<StorageSpace> getStorageSpace({String? path, int? lowOnSpaceThreshold}) {
    return Future.value(
      StorageSpace(
        totalBytes: 1000000000,
        availableBytes: 400000000,
        thresholdBytes: lowOnSpaceThreshold,
      ),
    );
  }

  @override
  Future<List<StorageDrive>> getDrives({int? lowOnSpaceThreshold}) {
    return Future.value([
      StorageDrive(
        name: 'Mock Drive (C:)',
        mountPath: 'C:\\',
        driveType: DriveType.fixed,
        fileSystem: 'NTFS',
        isPrimary: true,
        space: StorageSpace(
          totalBytes: 500000000,
          availableBytes: 250000000,
          thresholdBytes: lowOnSpaceThreshold,
        ),
      ),
    ]);
  }

  @override
  Future<StorageSpace?> getDriveSpace(String mountPath, {int? lowOnSpaceThreshold}) {
    return Future.value(
      StorageSpace(
        totalBytes: 500000000,
        availableBytes: 250000000,
        thresholdBytes: lowOnSpaceThreshold,
      ),
    );
  }

  @override
  Future<AppStorageUsage> getAppStorage() {
    return Future.value(
      const AppStorageUsage(
        appSize: 20000000,
        dataSize: 30000000,
        cacheSize: 5000000,
        totalBytes: 55000000,
      ),
    );
  }
}

void main() {
  final StorageAnalysisPlatform initialPlatform = StorageAnalysisPlatform.instance;

  test('$MethodChannelStorageAnalysis is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelStorageAnalysis>());
  });

  group('StorageAnalysis facade with MockPlatform', () {
    late MockStorageAnalysisPlatform fakePlatform;

    setUp(() {
      fakePlatform = MockStorageAnalysisPlatform();
      StorageAnalysisPlatform.instance = fakePlatform;
    });

    test('getPlatformVersion delegates to platform', () async {
      expect(await StorageAnalysis.getPlatformVersion(), 'MockOS 1.0');
    });

    test('getStorageSpace delegates to platform', () async {
      final space = await StorageAnalysis.getStorageSpace(lowOnSpaceThreshold: 1000);
      expect(space.totalBytes, 1000000000);
      expect(space.availableBytes, 400000000);
      expect(space.usedBytes, 600000000);
    });

    test('getDrives delegates to platform', () async {
      final drives = await StorageAnalysis.getDrives();
      expect(drives.length, 1);
      expect(drives.first.name, 'Mock Drive (C:)');
      expect(drives.first.isPrimary, true);
    });

    test('getDriveSpace delegates to platform', () async {
      final space = await StorageAnalysis.getDriveSpace('C:\\');
      expect(space, isNotNull);
      expect(space!.totalBytes, 500000000);
    });

    test('getAppStorage delegates to platform', () async {
      final usage = await StorageAnalysis.getAppStorage();
      expect(usage.totalBytes, 55000000);
      expect(usage.appSize, 20000000);
    });

    test('watchDrives emits initial drives snapshot', () async {
      final stream = StorageAnalysis.watchDrives(interval: const Duration(seconds: 1));
      final firstEmission = await stream.first;
      expect(firstEmission.length, 1);
      expect(firstEmission.first.name, 'Mock Drive (C:)');
    });
  });
}
