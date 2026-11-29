#include "include/storage_analysis/storage_analysis_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "storage_analysis_plugin.h"

void StorageAnalysisPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  storage_analysis::StorageAnalysisPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
