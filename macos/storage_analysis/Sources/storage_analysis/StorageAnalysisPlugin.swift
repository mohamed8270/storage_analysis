import Cocoa
import FlutterMacOS

public class StorageAnalysisPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "storage_analysis", binaryMessenger: registrar.messenger)
    let instance = StorageAnalysisPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("macOS " + ProcessInfo.processInfo.operatingSystemVersionString)

    case "getStorageSpace":
      let args = call.arguments as? [String: Any]
      let customPath = args?["path"] as? String
      let space = queryStorageSpace(forPath: customPath)
      result(space)

    case "getDriveSpace":
      let args = call.arguments as? [String: Any]
      guard let mountPath = args?["mountPath"] as? String, !mountPath.isEmpty else {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "mountPath must not be empty", details: nil))
        return
      }
      let space = queryStorageSpace(forPath: mountPath)
      result(space)

    case "getDrives":
      let drives = queryDrives()
      result(drives)

    case "getAppStorage":
      let usage = queryAppStorageUsage()
      result(usage)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func queryStorageSpace(forPath customPath: String?) -> [String: Any] {
    let targetPath = (customPath != nil && !customPath!.isEmpty) ? customPath! : "/"
    let fileURL = URL(fileURLWithPath: targetPath, isDirectory: true)

    do {
      let values = try fileURL.resourceValues(forKeys: [
        .volumeTotalCapacityKey,
        .volumeAvailableCapacityKey,
        .volumeAvailableCapacityForImportantUsageKey
      ])

      let total = Int64(values.volumeTotalCapacity ?? 0)
      let rawFree = Int64(values.volumeAvailableCapacity ?? 0)
      let importantAvailable = values.volumeAvailableCapacityForImportantUsage ?? rawFree
      let used = max(0, total - importantAvailable)

      return [
        "totalBytes": total,
        "availableBytes": importantAvailable,
        "usedBytes": used,
        "freeBytes": rawFree
      ]
    } catch {
      return [
        "totalBytes": Int64(0),
        "availableBytes": Int64(0),
        "usedBytes": Int64(0),
        "freeBytes": Int64(0)
      ]
    }
  }

  private func queryDrives() -> [[String: Any]] {
    var drivesList: [[String: Any]] = []

    let keys: [URLResourceKey] = [
      .volumeNameKey,
      .volumeLocalizedNameKey,
      .volumeTotalCapacityKey,
      .volumeAvailableCapacityKey,
      .volumeAvailableCapacityForImportantUsageKey,
      .volumeIsRemovableKey,
      .volumeIsReadOnlyKey,
      .volumeIsInternalKey,
      .volumeUUIDStringKey
    ]

    let mountedURLs = FileManager.default.mountedVolumeURLs(
      includingResourceValuesForKeys: keys,
      options: [.skipHiddenVolumes]
    ) ?? []

    for url in mountedURLs {
      guard let values = try? url.resourceValues(forKeys: Set(keys)) else {
        continue
      }

      let mountPath = url.path
      let name = values.volumeLocalizedName ?? values.volumeName ?? url.lastPathComponent
      let isRemovable = values.volumeIsRemovable ?? false
      let isReadOnly = values.volumeIsReadOnly ?? false
      let isInternal = values.volumeIsInternal ?? true
      let isPrimary = (mountPath == "/")

      let driveType: String
      if isRemovable {
        driveType = "removable"
      } else if isInternal {
        driveType = "fixed"
      } else {
        driveType = "network"
      }

      let total = Int64(values.volumeTotalCapacity ?? 0)
      let rawFree = Int64(values.volumeAvailableCapacity ?? 0)
      let importantAvailable = values.volumeAvailableCapacityForImportantUsage ?? rawFree
      let used = max(0, total - importantAvailable)

      var driveMap: [String: Any] = [
        "name": name,
        "mountPath": mountPath,
        "driveType": driveType,
        "isRemovable": isRemovable,
        "isReadOnly": isReadOnly,
        "isPrimary": isPrimary,
        "totalBytes": total,
        "availableBytes": importantAvailable,
        "usedBytes": used,
        "freeBytes": rawFree
      ]

      if let uuid = values.volumeUUIDString {
        driveMap["uuid"] = uuid
      }

      drivesList.append(driveMap)
    }

    if drivesList.isEmpty {
      let space = queryStorageSpace(forPath: "/")
      drivesList.append([
        "name": "Macintosh HD",
        "mountPath": "/",
        "driveType": "fixed",
        "isRemovable": false,
        "isReadOnly": false,
        "isPrimary": true,
        "totalBytes": space["totalBytes"] ?? Int64(0),
        "availableBytes": space["availableBytes"] ?? Int64(0),
        "usedBytes": space["usedBytes"] ?? Int64(0),
        "freeBytes": space["freeBytes"] ?? Int64(0)
      ])
    }

    return drivesList
  }

  private func queryAppStorageUsage() -> [String: Any] {
    let fileManager = FileManager.default
    var dataSize: Int64 = 0
    var cacheSize: Int64 = 0
    var appSize: Int64 = 0

    let bundleURL = Bundle.main.bundleURL
    appSize = calculateDirectorySize(url: bundleURL)

    if let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
      dataSize = calculateDirectorySize(url: documentsURL)
    }

    if let cachesURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first {
      cacheSize = calculateDirectorySize(url: cachesURL)
    }

    let total = appSize + dataSize + cacheSize
    return [
      "appSize": appSize,
      "dataSize": dataSize,
      "cacheSize": cacheSize,
      "totalBytes": total
    ]
  }

  private func calculateDirectorySize(url: URL) -> Int64 {
    let fileManager = FileManager.default
    guard let enumerator = fileManager.enumerator(
      at: url,
      includingPropertiesForKeys: [.fileSizeKey],
      options: [.skipsHiddenFiles]
    ) else {
      return 0
    }
    var total: Int64 = 0
    for case let fileURL as URL in enumerator {
      if let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]), let size = values.fileSize {
        total += Int64(size)
      }
    }
    return total
  }
}
