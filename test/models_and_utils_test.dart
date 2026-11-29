import 'package:flutter_test/flutter_test.dart';
import 'package:storage_analysis/storage_analysis.dart';

void main() {
  group('ByteFormatter Tests', () {
    test('formats zero bytes correctly', () {
      expect(ByteFormatter.format(0), '0 B');
      expect(0.toFormattedBytes(), '0 B');
    });

    test('formats decimal (SI) units correctly', () {
      expect(ByteFormatter.format(1000), '1.00 KB');
      expect(ByteFormatter.format(1500000), '1.50 MB');
      expect(ByteFormatter.format(2500000000), '2.50 GB');
      expect(ByteFormatter.format(1000000000000), '1.00 TB');
    });

    test('formats binary (IEC) units correctly', () {
      expect(ByteFormatter.format(1024, format: ByteUnitFormat.binary), '1.00 KiB');
      expect(ByteFormatter.format(1048576, format: ByteUnitFormat.binary), '1.00 MiB');
      expect(ByteFormatter.format(1073741824, format: ByteUnitFormat.binary), '1.00 GiB');
    });

    test('conversion helpers work accurately', () {
      expect(ByteFormatter.toMegabytes(1000000), 1.0);
      expect(ByteFormatter.toMebibytes(1048576), 1.0);
      expect(ByteFormatter.toGigabytes(1000000000), 1.0);
      expect(ByteFormatter.toGibibytes(1073741824), 1.0);
    });
  });

  group('StorageSpace Tests', () {
    test('computes percentages and low on space correctly', () {
      final space = StorageSpace(
        totalBytes: 1000,
        availableBytes: 250,
      );

      expect(space.usedBytes, 750);
      expect(space.usedPercent, 75.0);
      expect(space.availablePercent, 25.0);
      expect(space.isLowOnSpace, false); // 25% > 10%
    });

    test('triggers isLowOnSpace on default threshold (<= 10%)', () {
      final space = StorageSpace(
        totalBytes: 1000,
        availableBytes: 80,
      );

      expect(space.isLowOnSpace, true);
    });

    test('respects custom thresholdBytes', () {
      final space = StorageSpace(
        totalBytes: 1000000,
        availableBytes: 200000, // 20%
        thresholdBytes: 250000, // threshold is 250k
      );

      expect(space.isLowOnSpace, true);
    });

    test('serializes and deserializes to/from map', () {
      final original = StorageSpace(
        totalBytes: 500000000,
        availableBytes: 200000000,
        freeBytes: 190000000,
        thresholdBytes: 50000000,
      );

      final map = original.toMap();
      final restored = StorageSpace.fromMap(map);

      expect(restored.totalBytes, original.totalBytes);
      expect(restored.availableBytes, original.availableBytes);
      expect(restored.usedBytes, original.usedBytes);
      expect(restored.freeBytes, original.freeBytes);
      expect(restored.thresholdBytes, original.thresholdBytes);
      expect(restored, equals(original));
    });
  });

  group('DriveType and FileCategory Tests', () {
    test('parses drive types from string safely', () {
      expect(DriveType.fromString('fixed'), DriveType.fixed);
      expect(DriveType.fromString('internal'), DriveType.fixed);
      expect(DriveType.fromString('removable'), DriveType.removable);
      expect(DriveType.fromString('sdcard'), DriveType.removable);
      expect(DriveType.fromString('network'), DriveType.network);
      expect(DriveType.fromString('optical'), DriveType.optical);
      expect(DriveType.fromString('ramdisk'), DriveType.ramdisk);
      expect(DriveType.fromString('unknown_val'), DriveType.unknown);
      expect(DriveType.fromString(null), DriveType.unknown);
    });

    test('categorizes extensions accurately', () {
      expect(FileCategory.fromExtension('mp4'), FileCategory.video);
      expect(FileCategory.fromExtension('.mov'), FileCategory.video);
      expect(FileCategory.fromExtension('.mp3'), FileCategory.audio);
      expect(FileCategory.fromExtension('jpg'), FileCategory.image);
      expect(FileCategory.fromExtension('.pdf'), FileCategory.document);
      expect(FileCategory.fromExtension('zip'), FileCategory.archive);
      expect(FileCategory.fromExtension('.dart'), FileCategory.code);
      expect(FileCategory.fromExtension('.unknownext123'), FileCategory.other);
      expect(FileCategory.fromExtension(null), FileCategory.other);
    });
  });

  group('StorageFileCandidate Tests', () {
    test('creates and toggles candidate selection', () {
      final candidate = StorageFileCandidate(
        path: '/test/video.mp4',
        name: 'video.mp4',
        sizeInBytes: 50000000,
        lastModified: DateTime(2026, 1, 1),
        extension: '.mp4',
        category: FileCategory.video,
        isSelected: false,
      );

      expect(candidate.formattedSize, '50.00 MB');
      expect(candidate.isSelected, false);

      final selected = candidate.copyWith(isSelected: true);
      expect(selected.isSelected, true);

      final map = candidate.toMap();
      final restored = StorageFileCandidate.fromMap(map);
      expect(restored.path, candidate.path);
      expect(restored.sizeInBytes, candidate.sizeInBytes);
      expect(restored.category, candidate.category);
    });
  });
}
