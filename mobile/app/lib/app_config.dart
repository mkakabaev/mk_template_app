import 'package:backend_client/backend_client.dart';
import 'package:core/core.dart';
import 'package:local_store/local_store.dart';
import 'package:ui/ui.dart';

enum Flavor {
  dev,
  stage,
  prod;

  /// Used when the build was started without `--flavor` (for example a plain `flutter run`).
  static const Flavor fallback = .dev;

  /// Resolves [name] (the `--flavor` value) to a [Flavor], or [fallback] when it is missing or unknown.
  static Flavor fromName(String? name) => Flavor.values.byNameOrNull(name) ?? fallback;
}

class AppConfig implements RiverpodPagesGate {
  final Flavor flavor;
  final String title;
  final LocalStoreEngine localStoreEngine;
  final BackendClientConfig backendClient;

  @override
  final bool shouldShowRiverpodPages;

  const AppConfig({
    required this.flavor,
    required this.title,
    required this.localStoreEngine,
    required this.shouldShowRiverpodPages,
    required this.backendClient,
  });

  factory AppConfig.fromFlavor(Flavor flavor) {
    const localStoreRaw = String.fromEnvironment('LOCAL_STORE', defaultValue: 'drift');
    const shouldShowRiverpodPages = bool.fromEnvironment('RIVERPOD_PAGES');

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
      shouldShowRiverpodPages: shouldShowRiverpodPages,
      backendClient: backendConfig,
    );
  }

  AppConfig copyWith({
    Flavor? flavor,
    String? title,
    LocalStoreEngine? localStoreEngine,
    bool? shouldShowRiverpodPages,
    BackendClientConfig? backendClient,
  }) => AppConfig(
    flavor: flavor ?? this.flavor,
    title: title ?? this.title,
    localStoreEngine: localStoreEngine ?? this.localStoreEngine,
    shouldShowRiverpodPages: shouldShowRiverpodPages ?? this.shouldShowRiverpodPages,
    backendClient: backendClient ?? this.backendClient,
  );
}
