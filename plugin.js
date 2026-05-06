const { withDangerousMod } = require('@expo/config-plugins');
const fs = require('fs');
const path = require('path');

module.exports = function withFabNativeTabs(config) {
  return withDangerousMod(config, [
    'ios',
    (config) => {
      const providerPath = path.join(
        config.modRequest.platformProjectRoot,
        'Pods/Target Support Files/Pods-myapp/ExpoModulesProvider.swift'
      );

      if (fs.existsSync(providerPath)) {
        let contents = fs.readFileSync(providerPath, 'utf8');

        if (!contents.includes('FabNativeTabsModule')) {
          contents = contents.replace(
            "import ExpoModulesCore",
            "import ExpoModulesCore\nimport fab_native_tabs"
          );
          contents = contents.replace(
            'return [',
            'return [\n      FabNativeTabsModule.self,'
          );
          fs.writeFileSync(providerPath, contents);
        }
      }

      return config;
    },
  ]);
};
