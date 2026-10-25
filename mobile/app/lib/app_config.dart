import 'package:flutter/services.dart';
import 'package:local_store/local_store.dart';

import 'package:app/di/di.dart';
import 'package:backend_client/backend_client.dart';
import 'package:ui/ui.dart';

enum Flavor { dev, stage, prod }

class AppConfig implements RiverpodPagesGate {
  final Flavor flavor;
  final String title;
  final LocalStoreEngine localStoreEngine;
  final bool riverpodPages;

  @override
  bool get enabled => riverpodPages;
  final BackendClientConfig backendClient;

  const AppConfig({
    required this.flavor,
    required this.title,
    required this.localStoreEngine,
    required this.riverpodPages,
    required this.backendClient,
  });

  factory AppConfig.fromFlavor(Flavor flavor) {
    const localStoreRaw = String.fromEnvironment('LOCAL_STORE', defaultValue: 'drift');
    const riverpodPages = bool.fromEnvironment('RIVERPOD_PAGES');

    final BackendClientConfig backendConfig;
    {
      final baseUrl = switch (flavor) {
        .dev || .stage || .prod => 'http://mk-template-app-backend:8000',
      };

      const backendClientKey = 'BACKEND_CLIENT';
      const backendClientRaw = String.fromEnvironment(backendClientKey, defaultValue: 'rest');
      switch (backendClientRaw) {
        case 'rest':
          backendConfig = RestAndWinSocketClientConfig(
            baseUrl: buildBaseUrl(baseUrl),
            realtimeUrl: buildRealtimeUrl(baseUrl, path: '/ws'),
          );
        case 'graphql':
          backendConfig = GraphqlClientConfig(
            baseUrl: buildBaseUrl(baseUrl, path: '/graphql'),
            realtimeUrl: buildRealtimeUrl(baseUrl, path: '/graphql'),
          );
        default:
          throw ArgumentError.value(backendClientRaw, backendClientKey, 'Expected rest or graphql');
      }
    }

    return AppConfig(
      flavor: flavor,
      title: switch (flavor) {
        .dev => 'MK Template App Dev',
        .stage => 'MK Template App Stage',
        .prod => 'MK Template App',
      },
      localStoreEngine: .values.byName(localStoreRaw),
      riverpodPages: riverpodPages,
      backendClient: backendConfig,
    );
  }

  AppConfig copyWith({
    Flavor? flavor,
    String? title,
    LocalStoreEngine? localStoreEngine,
    bool? riverpodPages,
    BackendClientConfig? backendClient,
  }) => AppConfig(
    flavor: flavor ?? this.flavor,
    title: title ?? this.title,
    localStoreEngine: localStoreEngine ?? this.localStoreEngine,
    riverpodPages: riverpodPages ?? this.riverpodPages,
    backendClient: backendClient ?? this.backendClient,
  );
}

@module
abstract class AppConfigModule {
  @lazySingleton
  AppConfig appConfig() => AppConfig.fromFlavor(Flavor.values.byName(appFlavor ?? "?"));

  @lazySingleton
  BackendClientConfig backendClientConfig(AppConfig config) => config.backendClient;

  @lazySingleton
  RiverpodPagesGate riverpodPagesGate(AppConfig config) => config;
}
