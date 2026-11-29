//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <storage_analysis/storage_analysis_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) storage_analysis_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "StorageAnalysisPlugin");
  storage_analysis_plugin_register_with_registrar(storage_analysis_registrar);
}
