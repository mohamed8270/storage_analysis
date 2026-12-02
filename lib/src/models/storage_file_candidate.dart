import '../utils/byte_formatter.dart';
import 'file_category.dart';

/// Represents a candidate file discovered during storage inspection, suitable for user selection
/// and offloading / migration to cloud storage.
class StorageFileCandidate {
  /// Absolute file path on the local file system.
  final String path;

  /// File name with extension (e.g. "large_presentation.mp4").
  final String name;

  /// File size in bytes.
  final int sizeInBytes;

  /// Date and time when the file was last modified.
  final DateTime lastModified;

  /// File extension including or excluding leading dot (e.g. ".mp4" or "mp4").
  final String extension;

  /// Inferred high-level category of the file (video, audio, image, document, archive, code, other).
  final FileCategory category;

  /// Selection flag for interactive UI checkboxes (e.g. when preparing files for cloud offload).
  final bool isSelected;

  /// Creates a [StorageFileCandidate].
  const StorageFileCandidate({
    required this.path,
    required this.name,
    required this.sizeInBytes,
    required this.lastModified,
    required this.extension,
    required this.category,
    this.isSelected = false,
  });

  /// Formatted file size string (e.g. "250.40 MB").
  String get formattedSize => ByteFormatter.format(sizeInBytes);

  // --- Numeric Unit Getters ---

  /// File size converted to [unit].
  double sizeIn(StorageUnit unit) => sizeInBytes.toStorageUnit(unit);

  /// File size in Kilobytes (Decimal).
  double get sizeInKB => sizeInBytes.toKB;

  /// File size in Megabytes (Decimal).
  double get sizeInMB => sizeInBytes.toMB;

  /// File size in Gigabytes (Decimal).
  double get sizeInGB => sizeInBytes.toGB;

  /// File size in Mebibytes (Binary).
  double get sizeInMiB => sizeInBytes.toMiB;

  /// File size in Gibibytes (Binary).
  double get sizeInGiB => sizeInBytes.toGiB;

  /// Convenient helper to toggle or update selection state.
  StorageFileCandidate copyWith({
    String? path,
    String? name,
    int? sizeInBytes,
    DateTime? lastModified,
    String? extension,
    FileCategory? category,
    bool? isSelected,
  }) {
    return StorageFileCandidate(
      path: path ?? this.path,
      name: name ?? this.name,
      sizeInBytes: sizeInBytes ?? this.sizeInBytes,
      lastModified: lastModified ?? this.lastModified,
      extension: extension ?? this.extension,
      category: category ?? this.category,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  /// Deserializes a [StorageFileCandidate] from a map.
  factory StorageFileCandidate.fromMap(Map<dynamic, dynamic> map) {
    return StorageFileCandidate(
      path: map['path'] as String? ?? '',
      name: map['name'] as String? ?? '',
      sizeInBytes: (map['sizeInBytes'] as num?)?.toInt() ?? 0,
      lastModified: map['lastModified'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['lastModified'] as int)
          : DateTime.tryParse(map['lastModified']?.toString() ?? '') ?? DateTime.now(),
      extension: map['extension'] as String? ?? '',
      category: FileCategory.values.firstWhere(
        (c) => c.name == (map['category'] as String?),
        orElse: () => FileCategory.other,
      ),
      isSelected: map['isSelected'] as bool? ?? false,
    );
  }

  /// Serializes this [StorageFileCandidate] into a map.
  Map<String, dynamic> toMap() {
    return {
      'path': path,
      'name': name,
      'sizeInBytes': sizeInBytes,
      'lastModified': lastModified.toIso8601String(),
      'extension': extension,
      'category': category.name,
      'isSelected': isSelected,
      'formattedSize': formattedSize,
    };
  }

  @override
  String toString() =>
      'StorageFileCandidate(name: $name, size: $formattedSize, category: ${category.name}, selected: $isSelected)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageFileCandidate &&
          runtimeType == other.runtimeType &&
          path == other.path &&
          sizeInBytes == other.sizeInBytes &&
          isSelected == other.isSelected;

  @override
  int get hashCode => path.hashCode ^ sizeInBytes.hashCode ^ isSelected.hashCode;
}
