package com.storageanalysis.storage_analysis

import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.os.storage.StorageManager
import android.os.storage.StorageVolume
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.File

/** StorageAnalysisPlugin */
class StorageAnalysisPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private var applicationContext: Context? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "storage_analysis")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getPlatformVersion" -> {
                result.success("Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})")
            }
            "getStorageSpace" -> {
                val path = call.argument<String>("path")
                val space = queryStorageSpace(path)
                result.success(space)
            }
            "getDriveSpace" -> {
                val mountPath = call.argument<String>("mountPath")
                if (mountPath.isNullOrEmpty()) {
                    result.error("INVALID_ARGUMENT", "mountPath must not be empty", null)
                    return
                }
                val space = queryStorageSpace(mountPath)
                result.success(space)
            }
            "getDrives" -> {
                val drives = queryStorageDrives()
                result.success(drives)
            }
            "getAppStorage" -> {
                val usage = queryAppStorageUsage()
                result.success(usage)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun queryStorageSpace(customPath: String?): Map<String, Any> {
        val path = if (!customPath.isNullOrEmpty()) {
            customPath
        } else {
            Environment.getDataDirectory().absolutePath
        }

        return try {
            val stat = StatFs(path)
            val blockSize = stat.blockSizeLong
            val totalBlocks = stat.blockCountLong
            val availableBlocks = stat.availableBlocksLong
            val freeBlocks = stat.freeBlocksLong

            val totalBytes = totalBlocks * blockSize
            val availableBytes = availableBlocks * blockSize
            val freeBytes = freeBlocks * blockSize
            val usedBytes = if (totalBytes >= availableBytes) totalBytes - availableBytes else 0L

            mapOf(
                "totalBytes" to totalBytes,
                "availableBytes" to availableBytes,
                "usedBytes" to usedBytes,
                "freeBytes" to freeBytes
            )
        } catch (e: Exception) {
            mapOf(
                "totalBytes" to 0L,
                "availableBytes" to 0L,
                "usedBytes" to 0L,
                "freeBytes" to 0L
            )
        }
    }

    private fun queryStorageDrives(): List<Map<String, Any>> {
        val drivesList = mutableListOf<Map<String, Any>>()
        val context = applicationContext ?: return drivesList

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val storageManager = context.getSystemService(Context.STORAGE_SERVICE) as? StorageManager
            if (storageManager != null) {
                val volumes: List<StorageVolume> = storageManager.storageVolumes
                for (volume in volumes) {
                    val state = volume.state
                    if (state != Environment.MEDIA_MOUNTED && state != Environment.MEDIA_MOUNTED_READ_ONLY) {
                        continue
                    }

                    val isPrimary = volume.isPrimary
                    val isRemovable = volume.isRemovable
                    val isReadOnly = (state == Environment.MEDIA_MOUNTED_READ_ONLY)

                    val name = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                        volume.getDescription(context)
                    } else {
                        if (isPrimary) "Internal Storage" else if (isRemovable) "SD Card / Removable" else "Storage Volume"
                    }

                    var volumePath: String? = null
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                        volumePath = volume.directory?.absolutePath
                    }
                    if (volumePath == null) {
                        try {
                            val getPathMethod = volume.javaClass.getMethod("getPath")
                            volumePath = getPathMethod.invoke(volume) as? String
                        } catch (_: Exception) {
                            if (isPrimary) {
                                volumePath = Environment.getDataDirectory().absolutePath
                            }
                        }
                    }

                    if (volumePath == null) {
                        volumePath = if (isPrimary) Environment.getDataDirectory().absolutePath else "/storage/${volume.uuid ?: "unknown"}"
                    }

                    val space = queryStorageSpace(volumePath)

                    val driveMap = mutableMapOf<String, Any>(
                        "name" to name,
                        "mountPath" to volumePath,
                        "driveType" to (if (isRemovable) "removable" else "fixed"),
                        "isRemovable" to isRemovable,
                        "isReadOnly" to isReadOnly,
                        "isPrimary" to isPrimary,
                        "totalBytes" to (space["totalBytes"] ?: 0L),
                        "availableBytes" to (space["availableBytes"] ?: 0L),
                        "usedBytes" to (space["usedBytes"] ?: 0L),
                        "freeBytes" to (space["freeBytes"] ?: 0L)
                    )

                    volume.uuid?.let { driveMap["uuid"] = it }

                    drivesList.add(driveMap)
                }
            }
        }

        // Fallback if no volumes were added
        if (drivesList.isEmpty()) {
            val dataDir = Environment.getDataDirectory()
            val space = queryStorageSpace(dataDir.absolutePath)
            drivesList.add(
                mapOf(
                    "name" to "Internal Storage",
                    "mountPath" to dataDir.absolutePath,
                    "driveType" to "fixed",
                    "isRemovable" to false,
                    "isReadOnly" to false,
                    "isPrimary" to true,
                    "totalBytes" to (space["totalBytes"] ?: 0L),
                    "availableBytes" to (space["availableBytes"] ?: 0L),
                    "usedBytes" to (space["usedBytes"] ?: 0L),
                    "freeBytes" to (space["freeBytes"] ?: 0L)
                )
            )
        }

        return drivesList
    }

    private fun queryAppStorageUsage(): Map<String, Any> {
        val context = applicationContext ?: return mapOf(
            "appSize" to 0L,
            "dataSize" to 0L,
            "cacheSize" to 0L,
            "totalBytes" to 0L
        )

        var appSize = 0L
        var dataSize = 0L
        var cacheSize = 0L

        try {
            val appInfo = context.applicationInfo
            val sourceFile = File(appInfo.sourceDir)
            if (sourceFile.exists()) {
                appSize = sourceFile.length()
            }
        } catch (_: Exception) {}

        try {
            dataSize = calculateDirSize(context.filesDir)
        } catch (_: Exception) {}

        try {
            cacheSize = calculateDirSize(context.cacheDir)
        } catch (_: Exception) {}

        val total = appSize + dataSize + cacheSize
        return mapOf(
            "appSize" to appSize,
            "dataSize" to dataSize,
            "cacheSize" to cacheSize,
            "totalBytes" to total
        )
    }

    private fun calculateDirSize(dir: File?): Long {
        if (dir == null || !dir.exists()) return 0L
        var size = 0L
        val children = dir.listFiles() ?: return 0L
        for (f in children) {
            size += if (f.isDirectory) calculateDirSize(f) else f.length()
        }
        return size
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        applicationContext = null
    }
}
