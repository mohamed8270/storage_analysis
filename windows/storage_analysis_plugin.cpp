#include "storage_analysis_plugin.h"

// This must be included before many other Windows headers.
#include <windows.h>
#include <VersionHelpers.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <iomanip>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

namespace storage_analysis {

namespace {

std::string Utf8FromUtf16(const std::wstring& utf16) {
  if (utf16.empty()) return std::string();
  int size_needed = WideCharToMultiByte(CP_UTF8, 0, utf16.data(), static_cast<int>(utf16.size()), NULL, 0, NULL, NULL);
  std::string utf8(size_needed, 0);
  WideCharToMultiByte(CP_UTF8, 0, utf16.data(), static_cast<int>(utf16.size()), &utf8[0], size_needed, NULL, NULL);
  return utf8;
}

std::wstring Utf16FromUtf8(const std::string& utf8) {
  if (utf8.empty()) return std::wstring();
  int size_needed = MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), NULL, 0);
  std::wstring utf16(size_needed, 0);
  MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), &utf16[0], size_needed);
  return utf16;
}

std::wstring GetSystemDriveLetter() {
  WCHAR system_dir[MAX_PATH];
  if (GetSystemDirectoryW(system_dir, MAX_PATH) > 0) {
    if (system_dir[1] == L':') {
      return std::wstring(1, system_dir[0]) + L":\\";
    }
  }
  return L"C:\\";
}

std::string DriveTypeToString(UINT drive_type) {
  switch (drive_type) {
    case DRIVE_FIXED:
      return "fixed";
    case DRIVE_REMOVABLE:
      return "removable";
    case DRIVE_REMOTE:
      return "network";
    case DRIVE_CDROM:
      return "optical";
    case DRIVE_RAMDISK:
      return "ramdisk";
    default:
      return "unknown";
  }
}

flutter::EncodableMap QueryStorageSpaceForPath(const std::wstring& directory_path) {
  ULARGE_INTEGER free_bytes_available;
  ULARGE_INTEGER total_number_of_bytes;
  ULARGE_INTEGER total_number_of_free_bytes;

  BOOL success = GetDiskFreeSpaceExW(
      directory_path.c_str(),
      &free_bytes_available,
      &total_number_of_bytes,
      &total_number_of_free_bytes);

  flutter::EncodableMap result;
  if (success) {
    int64_t total = static_cast<int64_t>(total_number_of_bytes.QuadPart);
    int64_t available = static_cast<int64_t>(free_bytes_available.QuadPart);
    int64_t free = static_cast<int64_t>(total_number_of_free_bytes.QuadPart);
    int64_t used = total >= available ? (total - available) : 0;

    result[flutter::EncodableValue("totalBytes")] = flutter::EncodableValue(total);
    result[flutter::EncodableValue("availableBytes")] = flutter::EncodableValue(available);
    result[flutter::EncodableValue("usedBytes")] = flutter::EncodableValue(used);
    result[flutter::EncodableValue("freeBytes")] = flutter::EncodableValue(free);
  } else {
    result[flutter::EncodableValue("totalBytes")] = flutter::EncodableValue(static_cast<int64_t>(0));
    result[flutter::EncodableValue("availableBytes")] = flutter::EncodableValue(static_cast<int64_t>(0));
    result[flutter::EncodableValue("usedBytes")] = flutter::EncodableValue(static_cast<int64_t>(0));
    result[flutter::EncodableValue("freeBytes")] = flutter::EncodableValue(static_cast<int64_t>(0));
  }
  return result;
}

}  // namespace

// static
void StorageAnalysisPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "storage_analysis",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<StorageAnalysisPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

StorageAnalysisPlugin::StorageAnalysisPlugin() {}

StorageAnalysisPlugin::~StorageAnalysisPlugin() {}

void StorageAnalysisPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method_name = method_call.method_name();

  if (method_name == "getPlatformVersion") {
    std::ostringstream version_stream;
    version_stream << "Windows ";
    if (IsWindows10OrGreater()) {
      version_stream << "10+";
    } else if (IsWindows8OrGreater()) {
      version_stream << "8";
    } else if (IsWindows7OrGreater()) {
      version_stream << "7";
    }
    result->Success(flutter::EncodableValue(version_stream.str()));
    return;
  }

  if (method_name == "getStorageSpace") {
    std::wstring path = GetSystemDriveLetter();
    if (method_call.arguments() && std::holds_alternative<flutter::EncodableMap>(*method_call.arguments())) {
      const auto& args = std::get<flutter::EncodableMap>(*method_call.arguments());
      auto it = args.find(flutter::EncodableValue("path"));
      if (it != args.end() && std::holds_alternative<std::string>(it->second)) {
        std::string raw_path = std::get<std::string>(it->second);
        if (!raw_path.empty()) {
          path = Utf16FromUtf8(raw_path);
        }
      }
    }

    flutter::EncodableMap space = QueryStorageSpaceForPath(path);
    result->Success(flutter::EncodableValue(space));
    return;
  }

  if (method_name == "getDriveSpace") {
    std::wstring mount_path;
    if (method_call.arguments() && std::holds_alternative<flutter::EncodableMap>(*method_call.arguments())) {
      const auto& args = std::get<flutter::EncodableMap>(*method_call.arguments());
      auto it = args.find(flutter::EncodableValue("mountPath"));
      if (it != args.end() && std::holds_alternative<std::string>(it->second)) {
        mount_path = Utf16FromUtf8(std::get<std::string>(it->second));
      }
    }

    if (mount_path.empty()) {
      result->Error("INVALID_ARGUMENT", "mountPath must not be empty");
      return;
    }

    flutter::EncodableMap space = QueryStorageSpaceForPath(mount_path);
    result->Success(flutter::EncodableValue(space));
    return;
  }

  if (method_name == "getDrives") {
    std::wstring system_drive = GetSystemDriveLetter();

    // Query logical drives
    DWORD buffer_len = GetLogicalDriveStringsW(0, NULL);
    if (buffer_len == 0) {
      result->Success(flutter::EncodableValue(flutter::EncodableList()));
      return;
    }

    std::vector<WCHAR> drive_strings(buffer_len + 1);
    DWORD fetched = GetLogicalDriveStringsW(buffer_len, drive_strings.data());
    if (fetched == 0) {
      result->Success(flutter::EncodableValue(flutter::EncodableList()));
      return;
    }

    flutter::EncodableList drives_list;
    const WCHAR* current_drive = drive_strings.data();

    while (*current_drive) {
      std::wstring drive_path(current_drive);
      UINT drive_type = GetDriveTypeW(drive_path.c_str());

      WCHAR volume_name_buffer[MAX_PATH + 1] = {0};
      WCHAR fs_name_buffer[MAX_PATH + 1] = {0};
      DWORD serial_number = 0;
      DWORD max_component_length = 0;
      DWORD fs_flags = 0;

      // Temporarily suppress Windows error dialogs (e.g. for empty CD-ROM / card reader drives)
      UINT old_error_mode = SetErrorMode(SEM_FAILCRITICALERRORS);

      BOOL info_success = GetVolumeInformationW(
          drive_path.c_str(),
          volume_name_buffer,
          MAX_PATH + 1,
          &serial_number,
          &max_component_length,
          &fs_flags,
          fs_name_buffer,
          MAX_PATH + 1);

      SetErrorMode(old_error_mode);

      std::string volume_label = Utf8FromUtf16(volume_name_buffer);
      std::string fs_name = Utf8FromUtf16(fs_name_buffer);
      std::string mount_path_utf8 = Utf8FromUtf16(drive_path);

      if (volume_label.empty()) {
        std::string drive_letter = mount_path_utf8.substr(0, 2);
        volume_label = "Local Disk (" + drive_letter + ")";
      }

      bool is_primary = (_wcsicmp(drive_path.c_str(), system_drive.c_str()) == 0);
      bool is_removable = (drive_type == DRIVE_REMOVABLE);
      bool is_read_only = (fs_flags & FILE_READ_ONLY_VOLUME) != 0;

      flutter::EncodableMap space = QueryStorageSpaceForPath(drive_path);

      flutter::EncodableMap drive_map;
      drive_map[flutter::EncodableValue("name")] = flutter::EncodableValue(volume_label);
      drive_map[flutter::EncodableValue("mountPath")] = flutter::EncodableValue(mount_path_utf8);
      drive_map[flutter::EncodableValue("driveType")] = flutter::EncodableValue(DriveTypeToString(drive_type));
      if (!fs_name.empty()) {
        drive_map[flutter::EncodableValue("fileSystem")] = flutter::EncodableValue(fs_name);
      }
      drive_map[flutter::EncodableValue("isRemovable")] = flutter::EncodableValue(is_removable);
      drive_map[flutter::EncodableValue("isReadOnly")] = flutter::EncodableValue(is_read_only);
      drive_map[flutter::EncodableValue("isPrimary")] = flutter::EncodableValue(is_primary);

      if (info_success && serial_number != 0) {
        std::stringstream ss;
        ss << std::hex << std::uppercase << std::setw(8) << std::setfill('0') << serial_number;
        drive_map[flutter::EncodableValue("uuid")] = flutter::EncodableValue(ss.str());
      }

      drive_map[flutter::EncodableValue("totalBytes")] = space[flutter::EncodableValue("totalBytes")];
      drive_map[flutter::EncodableValue("availableBytes")] = space[flutter::EncodableValue("availableBytes")];
      drive_map[flutter::EncodableValue("usedBytes")] = space[flutter::EncodableValue("usedBytes")];
      drive_map[flutter::EncodableValue("freeBytes")] = space[flutter::EncodableValue("freeBytes")];

      drives_list.push_back(flutter::EncodableValue(drive_map));

      // Move to next null-terminated string
      current_drive += wcslen(current_drive) + 1;
    }

    result->Success(flutter::EncodableValue(drives_list));
    return;
  }

  if (method_name == "getAppStorage") {
    WCHAR exe_path[MAX_PATH] = {0};
    GetModuleFileNameW(NULL, exe_path, MAX_PATH);

    int64_t app_size = 0;
    HANDLE file_handle = CreateFileW(
        exe_path,
        GENERIC_READ,
        FILE_SHARE_READ,
        NULL,
        OPEN_EXISTING,
        FILE_ATTRIBUTE_NORMAL,
        NULL);

    if (file_handle != INVALID_HANDLE_VALUE) {
      LARGE_INTEGER fsize;
      if (GetFileSizeEx(file_handle, &fsize)) {
        app_size = static_cast<int64_t>(fsize.QuadPart);
      }
      CloseHandle(file_handle);
    }

    flutter::EncodableMap usage;
    usage[flutter::EncodableValue("appSize")] = flutter::EncodableValue(app_size);
    usage[flutter::EncodableValue("dataSize")] = flutter::EncodableValue(static_cast<int64_t>(0));
    usage[flutter::EncodableValue("cacheSize")] = flutter::EncodableValue(static_cast<int64_t>(0));
    usage[flutter::EncodableValue("totalBytes")] = flutter::EncodableValue(app_size);

    result->Success(flutter::EncodableValue(usage));
    return;
  }

  result->NotImplemented();
}

}  // namespace storage_analysis
