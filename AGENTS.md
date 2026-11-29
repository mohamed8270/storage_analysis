# AGENTS.md — Agent & Contributor Development Guide

Welcome! This document provides architectural context, development rules, and workflow guidance for AI coding agents and human developers maintaining or extending **`storage_analysis`**.

---

## 1. Project Overview & Mission

`storage_analysis` is an open-source Flutter plugin engineered to provide reliable, high-performance storage inspection across **all 6 Flutter platforms** (Android, iOS, Windows, macOS, Linux, and Web).

The package was developed specifically to solve the cross-platform storage fragmentation problem for cloud storage applications, offering:
1. **Device Capacity & Utilization:** Query total, available, and used storage bytes with Decimal/Binary formatters.
2. **Drive & Partition Enumeration:** List physical disks, mounted USB drives, SD cards, and network shares.
3. **Storage Inspector:** Asynchronously scan directory trees in background isolates to identify space hogs and categorize files.
4. **Cloud Migration Candidates:** Return structured `StorageFileCandidate` models directly bindable to UI checkboxes for cloud backup offloading.

---

## 2. Repository Structure

```
storage_analysis/
├── lib/
│   ├── storage_analysis.dart                   # Main public API facade & exports
│   ├── storage_analysis_platform_interface.dart # Platform interface contract
│   ├── storage_analysis_method_channel.dart    # MethodChannel bridge implementation
│   ├── storage_analysis_web.dart               # Web implementation using package:web
│   └── src/
│       ├── models/                             # Data models: StorageSpace, StorageDrive,
│       │                                       # DriveType, FileCategory, StorageFileCandidate,
│       │                                       # StorageScanProgress
│       ├── inspector/                          # Directory scanner:
│       │   ├── storage_inspector.dart          # Facade with conditional web/io imports
│       │   ├── storage_inspector_io.dart       # Asynchronous isolate scanner (native)
│       │   └── storage_inspector_web.dart      # Web sandbox stub
│       └── utils/
│           └── byte_formatter.dart             # SI (Decimal) & IEC (Binary) byte formatting
├── android/                                    # Kotlin implementation (StorageManager & StatFs)
├── ios/                                        # Swift implementation (URLResourceValues & PrivacyInfo)
├── macos/                                      # Swift implementation (mountedVolumeURLs & PrivacyInfo)
├── windows/                                    # Win32 C++ implementation (GetDiskFreeSpaceExW, etc.)
├── linux/                                      # Linux C++ implementation (statvfs64 & /proc/mounts)
├── example/                                    # Interactive Material 3 Flutter demo app
├── test/                                       # Unit and MethodChannel test suite
├── pubspec.yaml                                # Package metadata & dependencies
├── README.md                                   # User-facing documentation & OS compatibility
├── CHANGELOG.md                                # Release version history
└── LICENSE                                     # MIT License
```

---

## 3. Strict Development Rules for Agents

Whenever an agent makes modifications to this repository, the following rules **must** be obeyed:

### Rule 1: Always Bump Version & Update CHANGELOG
Per user and maintainer policy: **Whenever you work on this project and make an edit, update the version in `pubspec.yaml` and add an entry in `CHANGELOG.md`**.
- Format: Semantic Versioning (`0.1.x`).
- Keep `pubspec.yaml` and `CHANGELOG.md` synchronized.

### Rule 2: Preserve Apple Privacy Manifest Compliance
- Modern iOS and macOS require `PrivacyInfo.xcprivacy` declaring access to disk space APIs under category `NSPrivacyAccessedAPICategoryDiskSpace` with reason code `85F4.1`.
- **Never delete or break** `ios/storage_analysis/Resources/PrivacyInfo.xcprivacy` or `macos/storage_analysis/Resources/PrivacyInfo.xcprivacy`. Without this, App Store automated review rejects submissions.

### Rule 3: Guard Platform Imports (Web vs I/O)
- Flutter Web **cannot** import `dart:io`.
- Any code using `dart:io` (e.g. `Directory`, `File`) must reside in an `_io.dart` file and be conditionally exported or imported via `if (dart.library.js_interop)`.

### Rule 4: Zero-Warning Quality Bar
Before concluding any task:
1. `dart analyze .` must report **0 issues**.
2. `flutter test` must pass **all tests**.
3. `dart pub publish --dry-run` must report **0 warnings**.

---

## 4. Key Platform Mechanisms

| Platform | Location | Core API Used |
| :--- | :--- | :--- |
| **Android** | `android/.../StorageAnalysisPlugin.kt` | `StorageManager.storageVolumes` (API 24+) & `StatFs` |
| **iOS** | `ios/.../StorageAnalysisPlugin.swift` | `volumeAvailableCapacityForImportantUsageKey` (accounts for APFS purgeable cache) |
| **macOS** | `macos/.../StorageAnalysisPlugin.swift` | `FileManager.default.mountedVolumeURLs` |
| **Windows** | `windows/storage_analysis_plugin.cpp` | `GetDiskFreeSpaceExW`, `GetLogicalDriveStringsW`, `GetVolumeInformationW` |
| **Linux** | `linux/storage_analysis_plugin.cc` | `statvfs64` + `/proc/mounts` |
| **Web** | `lib/storage_analysis_web.dart` | `web.window.navigator.storage.estimate()` via `package:web` |

---

## 5. Verification Commands

Run these commands in PowerShell or Bash from the project root:

```powershell
# 1. Run all unit & channel tests
flutter test

# 2. Run widget test in example
flutter test example/test/widget_test.dart

# 3. Run full static analysis
dart analyze .

# 4. Dry-run pub package validation
dart pub publish --dry-run
```

---

## 6. How to Extend the Package

- **Adding a new file category:**
  Update `FileCategory` in `lib/src/models/file_category.dart` and add corresponding extensions and test cases in `test/models_and_utils_test.dart`.
- **Adding new drive attributes (e.g. bus type, SSD vs HDD detection):**
  Add property to `StorageDrive`, update `StorageDrive.fromMap()` and `toMap()`, then update platform native implementations in `windows`, `macos`, and `linux`.
- **Adding folder size calculation:**
  Implement within `StorageInspector` using async directory traversal.
