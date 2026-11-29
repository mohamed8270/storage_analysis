import Flutter
import UIKit

public class StorageAnalysisPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "storage_analysis", binaryMessenger: registrar.messenger())
    let instance = StorageAnalysisPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)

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

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func queryStorageSpace(forPath customPath: String?) -> [String: Any] {
    let targetPath = (customPath != nil && !customPath!.isEmpty) ? customPath! : NSHomeDirectory()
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
    let homePath = NSHomeDirectory()
    let space = queryStorageSpace(forPath: homePath)

    let primaryDrive: [String: Any] = [
      "name": "Internal Storage",
      "mountPath": homePath,
      "driveType": "fixed",
      "isRemovable": false,
      "isReadOnly": false,
      "isPrimary": true,
      "totalBytes": space["totalBytes"] ?? Int64(0),
      "availableBytes": space["availableBytes"] ?? Int64(0),
      "usedBytes": space["usedBytes"] ?? Int64(0),
      "freeBytes": space["freeBytes"] ?? Int64(0)
    ]

    return [primaryDrive]
  }
}
