import 'package:flutter/services.dart';

import 'package:app/di/di.dart';
import 'package:app/services/local_store/local_store.dart';

/// Build-time flavor (from `--flavor` / [appFlavor]).
enum Flavor { dev, stage, prod }

/// Immutable process configuration for the active [Flavor].
///
/// Prefer injecting this over reading flavor globals from services.
/// For runtime paths and similar process facts, see `AppRuntime`.
class AppConfig {
  final Flavor flavor;
  final String title;
  final String apiBaseUrl;
  final LocalStoreEngine localStoreEngine;
  final bool riverpodPages;

  const AppConfig({
    required this.flavor,
    required this.title,
    required this.apiBaseUrl,
    required this.localStoreEngine,
    required this.riverpodPages,
  });

  factory AppConfig.fromFlavor(Flavor flavor) {
    const localStoreRaw = String.fromEnvironment('LOCAL_STORE', defaultValue: 'drift');
    const riverpodPages = bool.fromEnvironment('RIVERPOD_PAGES');

    return AppConfig(
      flavor: flavor,
      title: switch (flavor) {
        Flavor.dev => 'MK Template App Dev',
        Flavor.stage => 'MK Template App Stage',
        Flavor.prod => 'MK Template App',
      },
      apiBaseUrl: switch (flavor) {
        Flavor.dev || Flavor.stage || Flavor.prod => 'http://127.0.0.1:8000',
      },
      localStoreEngine: LocalStoreEngine.values.byName(localStoreRaw),
      riverpodPages: riverpodPages,
    );
  }
}

@module
abstract class AppConfigModule {
  @lazySingleton
  AppConfig appConfig() => AppConfig.fromFlavor(Flavor.values.byName(appFlavor ?? "?"));
}
