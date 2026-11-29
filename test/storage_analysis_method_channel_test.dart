import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storage_analysis/storage_analysis_method_channel.dart';
import 'package:storage_analysis/src/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final MethodChannelStorageAnalysis platform = MethodChannelStorageAnalysis();
  const MethodChannel channel = MethodChannel('storage_analysis');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      switch (methodCall.method) {
        case 'getPlatformVersion':
          return 'TestOS 1.0';
        case 'getStorageSpace':
          return {
            'totalBytes': 2000000000,
            'availableBytes': 800000000,
            'usedBytes': 1200000000,
            'freeBytes': 750000000,
          };
        case 'getDrives':
          return [
            {
              'name': 'Primary SSD (C:)',
              'mountPath': 'C:\\',
              'driveType': 'fixed',
              'fileSystem': 'NTFS',
              'isRemovable': false,
              'isReadOnly': false,
              'isPrimary': true,
              'uuid': 'A1B2C3D4',
              'totalBytes': 1000000000,
              'availableBytes': 400000000,
              'usedBytes': 600000000,
              'freeBytes': 380000000,
            },
            {
              'name': 'USB Drive (E:)',
              'mountPath': 'E:\\',
              'driveType': 'removable',
              'fileSystem': 'exFAT',
              'isRemovable': true,
              'isReadOnly': false,
              'isPrimary': false,
              'totalBytes': 64000000000,
              'availableBytes': 32000000000,
              'usedBytes': 32000000000,
              'freeBytes': 32000000000,
            }
          ];
        case 'getDriveSpace':
          return {
            'totalBytes': 500000000,
            'availableBytes': 250000000,
            'usedBytes': 250000000,
            'freeBytes': 250000000,
          };
        case 'getAppStorage':
          return {
            'appSize': 15000000,
            'dataSize': 25000000,
            'cacheSize': 5000000,
            'totalBytes': 45000000,
          };
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion returns mock version', () async {
    expect(await platform.getPlatformVersion(), 'TestOS 1.0');
  });

  test('getStorageSpace returns parsed StorageSpace', () async {
    final space = await platform.getStorageSpace(lowOnSpaceThreshold: 500);
    expect(space.totalBytes, 2000000000);
    expect(space.availableBytes, 800000000);
    expect(space.usedBytes, 1200000000);
    expect(space.thresholdBytes, 500);
  });

  test('getDrives returns parsed list of StorageDrive', () async {
    final drives = await platform.getDrives();
    expect(drives.length, 2);

    final primary = drives.first;
    expect(primary.name, 'Primary SSD (C:)');
    expect(primary.mountPath, 'C:\\');
    expect(primary.driveType, DriveType.fixed);
    expect(primary.fileSystem, 'NTFS');
    expect(primary.isPrimary, true);
    expect(primary.isRemovable, false);
    expect(primary.uuid, 'A1B2C3D4');

    final usb = drives.last;
    expect(usb.name, 'USB Drive (E:)');
    expect(usb.isRemovable, true);
    expect(usb.driveType, DriveType.removable);
  });

  test('getDriveSpace returns drive space', () async {
    final space = await platform.getDriveSpace('C:\\');
    expect(space, isNotNull);
    expect(space!.totalBytes, 500000000);
  });

  test('getAppStorage returns parsed AppStorageUsage', () async {
    final usage = await platform.getAppStorage();
    expect(usage.totalBytes, 45000000);
    expect(usage.appSize, 15000000);
    expect(usage.dataSize, 25000000);
    expect(usage.cacheSize, 5000000);
  });
}
