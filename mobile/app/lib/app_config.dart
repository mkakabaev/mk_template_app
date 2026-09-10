import 'package:flutter/services.dart';

import 'package:app/di/di.dart';

/// Build-time flavor (from `--flavor` / [appFlavor]).
enum Flavor { dev, stage, prod }

/// Immutable process configuration for the active [Flavor].
///
/// Prefer injecting this over reading flavor globals from services.
class AppConfig {
  final Flavor flavor;
  final String title;
  final String apiBaseUrl;

  const AppConfig({required this.flavor, required this.title, required this.apiBaseUrl});

  factory AppConfig.current() => AppConfig.fromFlavor(Flavor.values.firstWhere((e) => e.name == appFlavor));

  factory AppConfig.fromFlavor(Flavor flavor) => AppConfig(
    flavor: flavor,
    title: switch (flavor) {
      Flavor.dev => 'MK Template App Dev',
      Flavor.stage => 'MK Template App Stage',
      Flavor.prod => 'MK Template App',
    },
    // Local FastAPI in `backend/`. iOS Simulator / desktop: 127.0.0.1.
    // Android emulator: http://10.0.2.2:8000. Physical device: machine LAN IP.
    apiBaseUrl: switch (flavor) {
      Flavor.dev || Flavor.stage || Flavor.prod => 'http://127.0.0.1:8000',
    },
  );
}

@module
abstract class AppConfigModule {
  @lazySingleton
  AppConfig appConfig() => AppConfig.current();
}
