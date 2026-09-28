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
        .dev => 'MK Template App Dev',
        .stage => 'MK Template App Stage',
        .prod => 'MK Template App',
      },
      apiBaseUrl: switch (flavor) {
        .dev || .stage || .prod => 'http://127.0.0.1:8000',
      },
      localStoreEngine: .values.byName(localStoreRaw),
      riverpodPages: riverpodPages,
    );
  }

  /// WebSocket endpoint for the same host as [apiBaseUrl].
  Uri get realtimeUrl {
    final http = Uri.parse(apiBaseUrl);
    final scheme = http.scheme == 'https' ? 'wss' : 'ws';
    return http.replace(scheme: scheme, path: '/ws');
  }

  AppConfig copyWith({
    Flavor? flavor,
    String? title,
    String? apiBaseUrl,
    LocalStoreEngine? localStoreEngine,
    bool? riverpodPages,
  }) => AppConfig(
    flavor: flavor ?? this.flavor,
    title: title ?? this.title,
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    localStoreEngine: localStoreEngine ?? this.localStoreEngine,
    riverpodPages: riverpodPages ?? this.riverpodPages,
  );
}

@module
abstract class AppConfigModule {
  @lazySingleton
  AppConfig appConfig() => AppConfig.fromFlavor(Flavor.values.byName(appFlavor ?? "?"));
}
