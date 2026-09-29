import 'package:flutter/services.dart';

import 'package:app/di/di.dart';
import 'package:app/services/backend_client/backend_client_config.dart';
import 'package:app/services/local_store/local_store.dart';

enum Flavor { dev, stage, prod }

class AppConfig {
  final Flavor flavor;
  final String title;
  final String apiBaseUrl;
  final LocalStoreEngine localStoreEngine;
  final bool riverpodPages;
  final BackendClientConfig backendClient;

  const AppConfig({
    required this.flavor,
    required this.title,
    required this.apiBaseUrl,
    required this.localStoreEngine,
    required this.riverpodPages,
    required this.backendClient,
  });

  factory AppConfig.fromFlavor(Flavor flavor) {
    const localStoreRaw = String.fromEnvironment('LOCAL_STORE', defaultValue: 'drift');
    const apiTransportRaw = String.fromEnvironment('API_TRANSPORT', defaultValue: 'rest');
    const riverpodPages = bool.fromEnvironment('RIVERPOD_PAGES');

    final apiBaseUrl = switch (flavor) {
      .dev || .stage || .prod => 'http://127.0.0.1:8000',
    };

    final realtimeUrlString = (() {
      final http = Uri.parse(apiBaseUrl);
      final scheme = http.scheme == 'https' ? 'wss' : 'ws';
      return http.replace(scheme: scheme, path: '/ws').toString();
    })();

    final apiTransport = switch (apiTransportRaw) {
      'rest' => RestAndWinSocketClientConfig(urlString: apiBaseUrl, realtimeUrlString: realtimeUrlString),
      'graphql' => GraphqlClientConfig.fromApiBaseUrl(apiBaseUrl, realtimeUrlString: realtimeUrlString),
      _ => throw ArgumentError.value(apiTransportRaw, 'API_TRANSPORT', 'Expected rest or graphql'),
    };

    return AppConfig(
      flavor: flavor,
      title: switch (flavor) {
        .dev => 'MK Template App Dev',
        .stage => 'MK Template App Stage',
        .prod => 'MK Template App',
      },
      apiBaseUrl: apiBaseUrl,
      localStoreEngine: .values.byName(localStoreRaw),
      riverpodPages: riverpodPages,
      backendClient: apiTransport,
    );
  }

  AppConfig copyWith({
    Flavor? flavor,
    String? title,
    String? apiBaseUrl,
    LocalStoreEngine? localStoreEngine,
    bool? riverpodPages,
    BackendClientConfig? backendClient,
  }) => AppConfig(
    flavor: flavor ?? this.flavor,
    title: title ?? this.title,
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    localStoreEngine: localStoreEngine ?? this.localStoreEngine,
    riverpodPages: riverpodPages ?? this.riverpodPages,
    backendClient: backendClient ?? this.backendClient,
  );
}

@module
abstract class AppConfigModule {
  @lazySingleton
  AppConfig appConfig() => AppConfig.fromFlavor(Flavor.values.byName(appFlavor ?? "?"));
}
