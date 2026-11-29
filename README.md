# storage_analysis

[![pub package](https://img.shields.io/pub/v/storage_analysis.svg)](https://pub.dev/packages/storage_analysis)
[![pub points](https://img.shields.io/pub/points/storage_analysis)](https://pub.dev/packages/storage_analysis/score)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/mohamed8270/storage_analysis/blob/main/LICENSE)

A modern, fast, cross-platform Flutter plugin to query device storage metrics, list drives and volumes, inspect disk space usage, find duplicate files, and select large candidates for cloud storage offloading.

Works across **Android**, **iOS**, **Windows**, **macOS**, **Linux**, and **Web**.

---

## Capabilities

- **Storage Space Summary:** Fetch overall capacity, used bytes, and available space with human-readable formatting.
- **Drive & Partition Discovery:** List all fixed disks, external USB drives, SD cards, optical drives, and network mounts.
- **Reactive Drive Stream:** Listen to real-time storage events (`watchDrives`) when USB flash drives or SD cards are plugged in or removed.
- **Duplicate File Detection:** Locate redundant copies across folders using two-phase chunked comparison and compute reclaimable space (`findDuplicates`).
- **Directory Size Calculation:** Fast recursive calculation of folder sizes, file counts, and folder counts (`getDirectorySize`).
- **App Storage Footprint:** Inspect space consumed by the app itself: binary code, user documents, and cache (`getAppStorage`).
- **Storage Inspector:** Asynchronously scans directory trees in background isolates to calculate category breakdowns and surface large file candidates.
- **Modern Apple Storage Handling:** Uses modern URL resource keys on iOS and macOS to accurately reflect purgeable space.
- **App Store Privacy Manifest:** Bundles `PrivacyInfo.xcprivacy` declaring disk space API usage reason (`85F4.1`).
- **Android Scoped Storage Friendly:** Uses `StorageManager` to inspect physical internal memory and removable SD cards or USB OTG drives.
- **Web Storage API Integration:** Connects to `navigator.storage.estimate()` to inspect origin quota and consumption.

---

## Supported Operating Systems & API Levels

| Platform | Minimum Supported Version / API | Recommended / Tested Versions | Native Mechanism |
| :--- | :--- | :--- | :--- |
| **Android** | **API 21+** (Android 5.0 Lollipop) | API 24–35 (Nougat through Android 15) | `StorageManager.storageVolumes` (API 24+), `StatFs`, `StorageStatsManager` (API 26+) |
| **iOS** | **iOS 11.0+** | iOS 11.0 – iOS 18+ | Foundation `URLResourceValues` (`.volumeAvailableCapacityForImportantUsageKey`) + `PrivacyInfo.xcprivacy` |
| **macOS** | **macOS 10.13+** (High Sierra) | macOS 10.13 – macOS 15+ (Sequoia) | `FileManager.default.mountedVolumeURLs` + `URLResourceValues` |
| **Windows** | **Windows 7 SP1** or newer | Windows 10, Windows 11 | Win32 API (`GetDiskFreeSpaceExW`, `GetLogicalDriveStringsW`, `GetVolumeInformationW`) |
| **Linux** | **Any modern Linux** (Kernel 2.6+) | Ubuntu, Debian, Fedora, Arch, etc. | POSIX `statvfs64` + `/proc/mounts` |
| **Web** | **Any modern browser** | Chrome 55+, Safari 11.1+, Firefox 57+, Edge 79+ | HTML5 Storage API (`navigator.storage.estimate()`) via `package:web` |

---

## Getting Started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  storage_analysis: ^0.2.0
```

Import it in your Dart code:

```dart
import 'package:storage_analysis/storage_analysis.dart';
```

---

## Code Examples

### 1. Check Primary Storage

```dart
final storage = await StorageAnalysis.getStorageSpace();

print('Total Space: ${storage.totalFormatted}');
print('Available: ${storage.availableFormatted}');
print('Used: ${storage.usedFormatted} (${storage.usedPercent.toStringAsFixed(1)}%)');
print('Low Space Warning: ${storage.isLowOnSpace}');
```

### 2. Enumerate Drives and Volumes

```dart
final drives = await StorageAnalysis.getDrives();

for (final drive in drives) {
  print('Name: ${drive.name}');
  print('Path: ${drive.mountPath}');
  print('Type: ${drive.driveType}');
  print('File System: ${drive.fileSystem ?? "N/A"}');
  print('Available: ${drive.availableFormatted} / ${drive.totalFormatted}');
  print('Is Primary: ${drive.isPrimary}, Removable: ${drive.isRemovable}');
}
```

### 3. Watch for Storage & Drive Changes (Hot-Plug)

```dart
// Listens for USB drive insertion, SD card ejection, or partition updates
final subscription = StorageAnalysis.watchDrives(
  interval: const Duration(seconds: 3),
).listen((drives) {
  print('Connected drives updated: ${drives.length} drives detected');
});
```

### 4. Find Duplicate Files

```dart
final List<DuplicateGroup> duplicates = await StorageAnalysis.findDuplicates(
  directoryPath: 'C:\\Users\\User\\Documents',
  minSizeInBytes: 10 * 1024, // 10 KB min
);

for (final group in duplicates) {
  print('Identical File Size: ${group.formattedFileSize}');
  print('Wasted Reclaimable Space: ${group.formattedWastedBytes}');
  for (final file in group.files) {
    print(' - ${file.path}');
  }
}
```

### 5. Calculate Folder Size

```dart
final DirectorySize dirSize = await StorageAnalysis.getDirectorySize(
  'C:\\Users\\User\\Downloads',
);

print('Total Folder Size: ${dirSize.formattedTotal}');
print('Contained Files: ${dirSize.fileCount}');
print('Contained Subfolders: ${dirSize.directoryCount}');
```

### 6. App-Specific Storage Footprint

```dart
final AppStorageUsage appStorage = await StorageAnalysis.getAppStorage();

print('App Binary: ${appStorage.formattedApp}');
print('User Data: ${appStorage.formattedData}');
print('Cache: ${appStorage.formattedCache}');
print('Total: ${appStorage.formattedTotal}');
```

### 7. Scan Storage for Cloud Offloading Candidates

```dart
final stream = StorageAnalysis.inspectDirectory(
  directoryPath: 'C:\\Users\\User\\Downloads',
  minSizeToFlag: 25 * 1024 * 1024, // 25 MB
  maxCandidates: 50,
);

await for (final progress in stream) {
  print('Scanned ${progress.filesScannedCount} files (${progress.formattedBytesScanned})...');
  
  if (progress.isCompleted) {
    for (final candidate in progress.candidates) {
      print('${candidate.name} - ${candidate.formattedSize} [${candidate.category.displayName}]');
    }
  }
}
```

---

## Contributing & License

Contributions, issues, and feature requests are welcome!
Visit the [GitHub repository](https://github.com/mohamed8270/storage_analysis) to get involved.

Licensed under the [MIT License](LICENSE).
