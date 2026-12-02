## 0.2.1

* **Numeric Unit Getters:** Added numeric unit getters (`KB`, `MB`, `GB`, `TB`, `MiB`, `GiB`, and `*In(StorageUnit)`) alongside existing formatted strings on `StorageSpace`, `StorageDrive`, `DuplicateGroup`, `DirectorySize`, `AppStorageUsage`, `StorageFileCandidate`, and `StorageScanProgress`.
* **Expanded `StorageUnit` & `ByteFormatter`:** Added `StorageUnit` enum, `ByteFormatter.convert()`, and `int` extension getters (`toKB`, `toMB`, `toGB`, `toTB`, `toKiB`, `toMiB`, `toGiB`, `toTiB`, `toStorageUnit()`).
* **Updated Documentation:** Updated `README.md` code examples across all sections to demonstrate both formatted strings and numeric values.

## 0.2.0

* **Fast Duplicate File Detection (`findDuplicates`):** Detect duplicate files using efficient two-phase chunked comparison and compute wasted reclaimable storage space (`DuplicateGroup`).
* **Directory Size Calculation (`getDirectorySize`):** Asynchronously compute aggregate size, total file count, and folder count (`DirectorySize`).
* **App-Specific Storage Breakdown (`getAppStorage`):** Query footprint consumed specifically by this application across executable code, user documents, and cache (`AppStorageUsage`).
* **Reactive Storage Event Stream (`watchDrives`):** Real-time broadcast stream emitting drive list updates when media (USB, SD cards, external partitions) is connected or disconnected.
* **Candidate File Deletion (`deleteCandidate`):** Safe file removal helper for cleaning up local space after cloud offloading.
* **GitHub Actions CI/CD:** Added automated continuous integration workflow for testing, analysis, and dry-run validation.

## 0.1.2

* Documented operating system and API level compatibility matrix across Android (API 21+), iOS (11.0+), macOS (10.13+), Windows, Linux, and Web.
* Added `AGENTS.md` specifying architecture, platform mechanics, and development rules for AI coding agents.
* Updated package repository and issue tracker URLs to official GitHub repository.

## 0.1.1

* Updated open-source LICENSE configuration for pub.dev publication.
* Prepared release assets and verified package metadata.

## 0.1.0

* Initial release of `storage_analysis`.
* Added cross-platform storage space metrics (`StorageSpace`) with decimal and binary unit formatters.
* Added multi-drive enumeration (`StorageDrive`, `DriveType`) across Windows, macOS, Linux, and Android.
* Added iOS purgeable space calculation with `volumeAvailableCapacityForImportantUsageKey` and privacy manifest.
* Added HTML5 Storage API integration for Flutter Web via `package:web`.
* Added `StorageInspector` engine for background directory scanning, file category breakdown, and cloud migration candidate discovery.
* Included comprehensive multi-platform example dashboard app.
