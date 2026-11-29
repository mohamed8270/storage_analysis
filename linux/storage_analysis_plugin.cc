#include "include/storage_analysis/storage_analysis_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/statvfs.h>
#include <sys/utsname.h>

#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <set>

#include "storage_analysis_plugin_private.h"

#define STORAGE_ANALYSIS_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), storage_analysis_plugin_get_type(), \
                              StorageAnalysisPlugin))

struct _StorageAnalysisPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(StorageAnalysisPlugin, storage_analysis_plugin, g_object_get_type())

static FlValue* query_storage_space_map(const char* path) {
  struct statvfs buf;
  int res = statvfs(path, &buf);

  FlValue* map = fl_value_new_map();
  if (res == 0) {
    int64_t frsize = static_cast<int64_t>(buf.f_frsize);
    int64_t total = static_cast<int64_t>(buf.f_blocks) * frsize;
    int64_t available = static_cast<int64_t>(buf.f_bavail) * frsize;
    int64_t free = static_cast<int64_t>(buf.f_bfree) * frsize;
    int64_t used = total >= available ? (total - available) : 0;

    fl_value_set_string_take(map, "totalBytes", fl_value_new_int(total));
    fl_value_set_string_take(map, "availableBytes", fl_value_new_int(available));
    fl_value_set_string_take(map, "usedBytes", fl_value_new_int(used));
    fl_value_set_string_take(map, "freeBytes", fl_value_new_int(free));
  } else {
    fl_value_set_string_take(map, "totalBytes", fl_value_new_int(0));
    fl_value_set_string_take(map, "availableBytes", fl_value_new_int(0));
    fl_value_set_string_take(map, "usedBytes", fl_value_new_int(0));
    fl_value_set_string_take(map, "freeBytes", fl_value_new_int(0));
  }
  return map;
}

static FlMethodResponse* handle_get_storage_space(FlMethodCall* method_call) {
  FlValue* args = fl_method_call_get_args(method_call);
  const char* target_path = "/";

  if (args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP) {
    FlValue* path_val = fl_value_lookup_string(args, "path");
    if (path_val != nullptr && fl_value_get_type(path_val) == FL_VALUE_TYPE_STRING) {
      const char* custom = fl_value_get_string(path_val);
      if (custom != nullptr && strlen(custom) > 0) {
        target_path = custom;
      }
    }
  }

  FlValue* result = query_storage_space_map(target_path);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static FlMethodResponse* handle_get_drive_space(FlMethodCall* method_call) {
  FlValue* args = fl_method_call_get_args(method_call);
  if (args == nullptr || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENT", "Arguments must be a map", nullptr));
  }

  FlValue* path_val = fl_value_lookup_string(args, "mountPath");
  if (path_val == nullptr || fl_value_get_type(path_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENT", "mountPath is required", nullptr));
  }

  const char* mount_path = fl_value_get_string(path_val);
  FlValue* result = query_storage_space_map(mount_path);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static FlMethodResponse* handle_get_drives() {
  FlValue* drives_list = fl_value_new_list();

  std::ifstream mounts_file("/proc/mounts");
  if (!mounts_file.is_open()) {
    // Fallback: root filesystem only
    FlValue* drive = fl_value_new_map();
    fl_value_set_string_take(drive, "name", fl_value_new_string("Root Volume"));
    fl_value_set_string_take(drive, "mountPath", fl_value_new_string("/"));
    fl_value_set_string_take(drive, "driveType", fl_value_new_string("fixed"));
    fl_value_set_string_take(drive, "isRemovable", fl_value_new_bool(false));
    fl_value_set_string_take(drive, "isReadOnly", fl_value_new_bool(false));
    fl_value_set_string_take(drive, "isPrimary", fl_value_new_bool(true));

    FlValue* space = query_storage_space_map("/");
    fl_value_set_string_take(drive, "totalBytes", fl_value_ref(fl_value_lookup_string(space, "totalBytes")));
    fl_value_set_string_take(drive, "availableBytes", fl_value_ref(fl_value_lookup_string(space, "availableBytes")));
    fl_value_set_string_take(drive, "usedBytes", fl_value_ref(fl_value_lookup_string(space, "usedBytes")));
    fl_value_set_string_take(drive, "freeBytes", fl_value_ref(fl_value_lookup_string(space, "freeBytes")));
    fl_value_destroy(space);

    fl_value_append_take(drives_list, drive);
    return FL_METHOD_RESPONSE(fl_method_success_response_new(drives_list));
  }

  static const std::set<std::string> ignored_fs = {
      "proc", "sysfs", "devpts", "tmpfs", "devtmpfs", "securityfs", "cgroup",
      "cgroup2", "pstore", "bpf", "autofs", "mqueue", "hugetlbfs", "debugfs",
      "tracefs", "configfs", "fusectl", "binfmt_misc", "ramfs", "overlay"
  };

  std::set<std::string> seen_mounts;
  std::string line;

  while (std::getline(mounts_file, line)) {
    std::istringstream iss(line);
    std::string device, mount_point, fstype, options;
    if (!(iss >> device >> mount_point >> fstype >> options)) {
      continue;
    }

    if (ignored_fs.find(fstype) != ignored_fs.end()) {
      continue;
    }

    // Ignore docker/snap/flatpak container mounts
    if (mount_point.rfind("/var/lib/docker", 0) == 0 ||
        mount_point.rfind("/snap", 0) == 0 ||
        mount_point.rfind("/var/lib/flatpak", 0) == 0) {
      continue;
    }

    if (seen_mounts.find(mount_point) != seen_mounts.end()) {
      continue;
    }
    seen_mounts.insert(mount_point);

    struct statvfs buf;
    if (statvfs(mount_point.c_str(), &buf) != 0) {
      continue;
    }

    int64_t frsize = static_cast<int64_t>(buf.f_frsize);
    int64_t total = static_cast<int64_t>(buf.f_blocks) * frsize;
    int64_t available = static_cast<int64_t>(buf.f_bavail) * frsize;
    int64_t free = static_cast<int64_t>(buf.f_bfree) * frsize;
    int64_t used = total >= available ? (total - available) : 0;

    // Skip pseudo zero-capacity mounts
    if (total == 0) continue;

    bool is_primary = (mount_point == "/");
    bool is_read_only = (buf.f_flag & ST_RDONLY) != 0;
    bool is_removable = (mount_point.rfind("/media/", 0) == 0 ||
                         mount_point.rfind("/run/media/", 0) == 0);

    std::string drive_type = "fixed";
    if (is_removable) {
      drive_type = "removable";
    } else if (fstype == "nfs" || fstype == "cifs" || fstype == "smbfs") {
      drive_type = "network";
    }

    std::string drive_name;
    if (is_primary) {
      drive_name = "Root Filesystem (/)";
    } else {
      size_t last_slash = mount_point.find_last_of('/');
      if (last_slash != std::string::npos && last_slash + 1 < mount_point.length()) {
        drive_name = mount_point.substr(last_slash + 1);
      } else {
        drive_name = mount_point;
      }
    }

    FlValue* drive = fl_value_new_map();
    fl_value_set_string_take(drive, "name", fl_value_new_string(drive_name.c_str()));
    fl_value_set_string_take(drive, "mountPath", fl_value_new_string(mount_point.c_str()));
    fl_value_set_string_take(drive, "driveType", fl_value_new_string(drive_type.c_str()));
    fl_value_set_string_take(drive, "fileSystem", fl_value_new_string(fstype.c_str()));
    fl_value_set_string_take(drive, "isRemovable", fl_value_new_bool(is_removable));
    fl_value_set_string_take(drive, "isReadOnly", fl_value_new_bool(is_read_only));
    fl_value_set_string_take(drive, "isPrimary", fl_value_new_bool(is_primary));
    fl_value_set_string_take(drive, "totalBytes", fl_value_new_int(total));
    fl_value_set_string_take(drive, "availableBytes", fl_value_new_int(available));
    fl_value_set_string_take(drive, "usedBytes", fl_value_new_int(used));
    fl_value_set_string_take(drive, "freeBytes", fl_value_new_int(free));

    fl_value_append_take(drives_list, drive);
  }

  // Fallback if list is empty
  if (fl_value_get_length(drives_list) == 0) {
    FlValue* drive = fl_value_new_map();
    fl_value_set_string_take(drive, "name", fl_value_new_string("Root Volume"));
    fl_value_set_string_take(drive, "mountPath", fl_value_new_string("/"));
    fl_value_set_string_take(drive, "driveType", fl_value_new_string("fixed"));
    fl_value_set_string_take(drive, "isRemovable", fl_value_new_bool(false));
    fl_value_set_string_take(drive, "isReadOnly", fl_value_new_bool(false));
    fl_value_set_string_take(drive, "isPrimary", fl_value_new_bool(true));

    FlValue* space = query_storage_space_map("/");
    fl_value_set_string_take(drive, "totalBytes", fl_value_ref(fl_value_lookup_string(space, "totalBytes")));
    fl_value_set_string_take(drive, "availableBytes", fl_value_ref(fl_value_lookup_string(space, "availableBytes")));
    fl_value_set_string_take(drive, "usedBytes", fl_value_ref(fl_value_lookup_string(space, "usedBytes")));
    fl_value_set_string_take(drive, "freeBytes", fl_value_ref(fl_value_lookup_string(space, "freeBytes")));
    fl_value_destroy(space);

    fl_value_append_take(drives_list, drive);
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(drives_list));
}

// Called when a method call is received from Flutter.
static void storage_analysis_plugin_handle_method_call(
    StorageAnalysisPlugin* self,
    FlMethodCall* method_call) {
  g_autoptr(FlMethodResponse) response = nullptr;

  const gchar* method = fl_method_call_get_name(method_call);

  if (strcmp(method, "getPlatformVersion") == 0) {
    response = get_platform_version();
  } else if (strcmp(method, "getStorageSpace") == 0) {
    response = handle_get_storage_space(method_call);
  } else if (strcmp(method, "getDriveSpace") == 0) {
    response = handle_get_drive_space(method_call);
  } else if (strcmp(method, "getDrives") == 0) {
    response = handle_get_drives();
  } else if (strcmp(method, "getAppStorage") == 0) {
    FlValue* usage = fl_value_new_map();
    fl_value_set_string_take(usage, "appSize", fl_value_new_int(0));
    fl_value_set_string_take(usage, "dataSize", fl_value_new_int(0));
    fl_value_set_string_take(usage, "cacheSize", fl_value_new_int(0));
    fl_value_set_string_take(usage, "totalBytes", fl_value_new_int(0));
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(usage));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

FlMethodResponse* get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  g_autofree gchar *version = g_strdup_printf("Linux %s", uname_data.version);
  g_autoptr(FlValue) result = fl_value_new_string(version);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static void storage_analysis_plugin_dispose(GObject* object) {
  G_OBJECT_CLASS(storage_analysis_plugin_parent_class)->dispose(object);
}

static void storage_analysis_plugin_class_init(StorageAnalysisPluginClass* klass) {
  G_OBJECT_CLASS(klass)->dispose = storage_analysis_plugin_dispose;
}

static void storage_analysis_plugin_init(StorageAnalysisPlugin* self) {}

static void method_call_cb(FlMethodChannel* channel, FlMethodCall* method_call,
                           gpointer user_data) {
  StorageAnalysisPlugin* plugin = STORAGE_ANALYSIS_PLUGIN(user_data);
  storage_analysis_plugin_handle_method_call(plugin, method_call);
}

void storage_analysis_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  StorageAnalysisPlugin* plugin = STORAGE_ANALYSIS_PLUGIN(
      g_object_new(storage_analysis_plugin_get_type(), nullptr));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel =
      fl_method_channel_new(fl_plugin_registrar_get_messenger(registrar),
                            "storage_analysis",
                            FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, method_call_cb,
                                            g_object_ref(plugin),
                                            g_object_unref);

  g_object_unref(plugin);
}
