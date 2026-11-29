# storage_analysis

[![pub package](https://img.shields.io/pub/v/storage_analysis.svg)](https://pub.dev/packages/storage_analysis)
[![pub points](https://img.shields.io/pub/points/storage_analysis)](https://pub.dev/packages/storage_analysis/score)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/mohamed8270/storage_analysis/blob/main/LICENSE)

A modern, fast, cross-platform Flutter plugin to query device storage metrics, list drives and volumes, inspect disk space usage, and find large files for cloud storage offloading.

Works across **Android**, **iOS**, **Windows**, **macOS**, **Linux**, and **Web**.

---

## Capabilities

- **Storage Space Summary:** Fetch overall capacity, used bytes, and available space with human-readable formatting.
- **Drive and Partition Discovery:** List all fixed disks, external USB drives, SD cards, optical drives, and network mounts.
- **Modern Apple Storage Handling:** Uses modern URL resource keys on iOS and macOS to accurately reflect purgeable space.
- **App Store Privacy Manifest:** Bundles `PrivacyInfo.xcprivacy` declaring disk space API usage reason (`85F4.1`).
- **Android Scoped Storage Friendly:** Uses `StorageManager` to inspect physical internal memory and removable SD cards or USB OTG drives.
- **Web Storage API Integration:** Connects to `navigator.storage.estimate()` to inspect origin quota and consumption.
- **Storage Inspector:** Asynchronously scans directory trees in background isolates to calculate category breakdowns and surface large file candidates.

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

### Platform-Specific Details

#### Android
- **API 21–23 (Lollipop / Marshmallow):** Fallback queries primary internal storage directory via `StatFs`.
- **API 24–29 (Nougat to Android 10):** Enumerate multiple `StorageVolume` instances (primary internal storage, external SD cards, USB OTG).
- **API 30+ (Android 11 to Android 15):** Full access to volume descriptions (`volume.getDescription(context)`) and direct directory handles (`volume.directory`), completely compliant with Google Play Scoped Storage policies.

#### iOS & macOS
- **Purgeable Space Awareness:** Older APIs (like `statfs` or `NSFileSystemFreeSize`) report inaccurate free space on APFS because the operating system treats purgeable caches as occupied. `storage_analysis` queries `volumeAvailableCapacityForImportantUsageKey`, giving the exact space available if the system purges temporary caches.
- **Privacy Manifest Included:** Apple enforces privacy manifests for disk space queries (`NSPrivacyAccessedAPICategoryDiskSpace`). This package bundles a verified `PrivacyInfo.xcprivacy` with reason code `85F4.1` to prevent App Store submission rejections.

#### Windows
- Employs Win32 `GetLogicalDriveStringsW` and `GetVolumeInformationW` to identify volume labels, file system types (NTFS, FAT32, exFAT), drive types (Fixed, Removable, Network, CD-ROM, RAM disk), and exact 64-bit byte counts.
- Uses `SEM_FAILCRITICALERRORS` to prevent system error popups when querying empty optical disc drives or unformatted removable media.

#### Linux
- Reads `/proc/mounts` while filtering out pseudo-filesystems (`proc`, `sysfs`, `cgroup`, `tmpfs`, `devtmpfs`, container overlay mounts) to list physical block devices and network shares cleanly.

#### Web
- Browsers isolate web applications in origin sandboxes. The package queries `navigator.storage.estimate()` to inspect quota and usage, gracefully degrading if running under insecure contexts (non-HTTPS).

---

## Getting Started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  storage_analysis: ^0.1.2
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
  print('Capacity: ${drive.totalFormatted}');
  print('Available: ${drive.availableFormatted}');
  print('Is Primary: ${drive.isPrimary}');
  print('Is Removable: ${drive.isRemovable}');
}
```

### 3. Scan for Large Files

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
