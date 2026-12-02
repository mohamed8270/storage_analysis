import '../utils/byte_formatter.dart';
import 'drive_type.dart';
import 'storage_space.dart';

/// Represents a distinct storage drive, disk partition, or mounted volume.
class StorageDrive {
  /// Display name or label of the drive (e.g. "Local Disk (C:)", "Backup SSD", "Internal Storage").
  final String name;

  /// Root mount path of the drive (e.g. "C:\\", "D:\\", "/", "/Volumes/External", "/storage/emulated/0").
  final String mountPath;

  /// Hardware classification of the drive (fixed, removable, network, optical, ramdisk, unknown).
  final DriveType driveType;

  /// File system format if available (e.g. "NTFS", "APFS", "ext4", "FAT32", "exFAT").
  final String? fileSystem;

  /// Whether the drive is removable (such as USB flash drive, external HDD, or SD card).
  final bool isRemovable;

  /// Whether the drive is mounted in read-only mode.
  final bool isReadOnly;

  /// Whether this is the primary system drive (or main internal mobile storage).
  final bool isPrimary;

  /// Storage capacity and usage metrics for this drive.
  final StorageSpace space;

  /// Unique volume identifier or UUID if provided by the operating system.
  final String? uuid;

  /// Creates a new [StorageDrive] instance.
  const StorageDrive({
    required this.name,
    required this.mountPath,
    required this.driveType,
    this.fileSystem,
    this.isRemovable = false,
    this.isReadOnly = false,
    this.isPrimary = false,
    required this.space,
    this.uuid,
  });

  /// Total capacity in bytes for this drive.
  int get totalBytes => space.totalBytes;

  /// Space in bytes currently available on this drive.
  int get availableBytes => space.availableBytes;

  /// Space in bytes currently used on this drive.
  int get usedBytes => space.usedBytes;

  /// Formatted total capacity string (e.g. "500.00 GB").
  String get totalFormatted => space.totalFormatted;

  /// Formatted available capacity string (e.g. "120.00 GB").
  String get availableFormatted => space.availableFormatted;

  /// Formatted used space string (e.g. "380.00 GB").
  String get usedFormatted => space.usedFormatted;

  // --- Numeric Unit Getters ---

  /// Total capacity in the given [unit].
  double totalIn(StorageUnit unit) => space.totalIn(unit);

  /// Available space in the given [unit].
  double availableIn(StorageUnit unit) => space.availableIn(unit);

  /// Used space in the given [unit].
  double usedIn(StorageUnit unit) => space.usedIn(unit);

  /// Total capacity in Kilobytes (Decimal).
  double get totalKB => space.totalKB;

  /// Available space in Kilobytes (Decimal).
  double get availableKB => space.availableKB;

  /// Used space in Kilobytes (Decimal).
  double get usedKB => space.usedKB;

  /// Total capacity in Megabytes (Decimal).
  double get totalMB => space.totalMB;

  /// Available space in Megabytes (Decimal).
  double get availableMB => space.availableMB;

  /// Used space in Megabytes (Decimal).
  double get usedMB => space.usedMB;

  /// Total capacity in Gigabytes (Decimal).
  double get totalGB => space.totalGB;

  /// Available space in Gigabytes (Decimal).
  double get availableGB => space.availableGB;

  /// Used space in Gigabytes (Decimal).
  double get usedGB => space.usedGB;

  /// Total capacity in Terabytes (Decimal).
  double get totalTB => space.totalTB;

  /// Available space in Terabytes (Decimal).
  double get availableTB => space.availableTB;

  /// Used space in Terabytes (Decimal).
  double get usedTB => space.usedTB;

  /// Total capacity in Mebibytes (Binary).
  double get totalMiB => space.totalMiB;

  /// Available space in Mebibytes (Binary).
  double get availableMiB => space.availableMiB;

  /// Used space in Mebibytes (Binary).
  double get usedMiB => space.usedMiB;

  /// Total capacity in Gibibytes (Binary).
  double get totalGiB => space.totalGiB;

  /// Available space in Gibibytes (Binary).
  double get availableGiB => space.availableGiB;

  /// Used space in Gibibytes (Binary).
  double get usedGiB => space.usedGiB;

  /// Percentage of space currently used on this drive.
  double get usedPercent => space.usedPercent;

  /// Percentage of space currently available on this drive.
  double get availablePercent => space.availablePercent;

  /// Whether this drive is running low on space.
  bool get isLowOnSpace => space.isLowOnSpace;

  /// Creates a copy of this [StorageDrive] with specified fields replaced.
  StorageDrive copyWith({
    String? name,
    String? mountPath,
    DriveType? driveType,
    String? fileSystem,
    bool? isRemovable,
    bool? isReadOnly,
    bool? isPrimary,
    StorageSpace? space,
    String? uuid,
  }) {
    return StorageDrive(
      name: name ?? this.name,
      mountPath: mountPath ?? this.mountPath,
      driveType: driveType ?? this.driveType,
      fileSystem: fileSystem ?? this.fileSystem,
      isRemovable: isRemovable ?? this.isRemovable,
      isReadOnly: isReadOnly ?? this.isReadOnly,
      isPrimary: isPrimary ?? this.isPrimary,
      space: space ?? this.space,
      uuid: uuid ?? this.uuid,
    );
  }

  /// Deserializes a [StorageDrive] from a map.
  factory StorageDrive.fromMap(Map<dynamic, dynamic> map) {
    final name = map['name'] as String? ?? 'Storage Drive';
    final mountPath = map['mountPath'] as String? ?? '';
    final driveTypeString = map['driveType'] as String?;
    final fileSystem = map['fileSystem'] as String?;
    final isRemovable = map['isRemovable'] as bool? ?? false;
    final isReadOnly = map['isReadOnly'] as bool? ?? false;
    final isPrimary = map['isPrimary'] as bool? ?? false;
    final uuid = map['uuid'] as String?;

    final spaceMap = map['space'] as Map<dynamic, dynamic>? ?? map;
    final space = StorageSpace.fromMap(spaceMap);

    return StorageDrive(
      name: name,
      mountPath: mountPath,
      driveType: DriveType.fromString(driveTypeString),
      fileSystem: fileSystem,
      isRemovable: isRemovable,
      isReadOnly: isReadOnly,
      isPrimary: isPrimary,
      space: space,
      uuid: uuid,
    );
  }

  /// Serializes this [StorageDrive] into a map.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mountPath': mountPath,
      'driveType': driveType.name,
      if (fileSystem != null) 'fileSystem': fileSystem,
      'isRemovable': isRemovable,
      'isReadOnly': isReadOnly,
      'isPrimary': isPrimary,
      if (uuid != null) 'uuid': uuid,
      'space': space.toMap(),
    };
  }

  @override
  String toString() =>
      'StorageDrive(name: $name, path: $mountPath, type: ${driveType.name}, fs: $fileSystem, space: $space)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageDrive &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          mountPath == other.mountPath &&
          driveType == other.driveType &&
          fileSystem == other.fileSystem &&
          isRemovable == other.isRemovable &&
          isReadOnly == other.isReadOnly &&
          isPrimary == other.isPrimary &&
          space == other.space &&
          uuid == other.uuid;

  @override
  int get hashCode =>
      name.hashCode ^
      mountPath.hashCode ^
      driveType.hashCode ^
      fileSystem.hashCode ^
      isRemovable.hashCode ^
      isReadOnly.hashCode ^
      isPrimary.hashCode ^
      space.hashCode ^
      uuid.hashCode;
}
