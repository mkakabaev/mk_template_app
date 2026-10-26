import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import 'package:app/app_config.dart';
import 'package:backend_client/backend_client.dart';
import 'package:ui/ui.dart';

@module
abstract class AppConfigModule {
  @lazySingleton
  AppConfig appConfig() => .fromFlavor(Flavor.values.byName(appFlavor ?? "?"));

  @lazySingleton
  BackendClientConfig backendClientConfig(AppConfig config) => config.backendClient;

  @lazySingleton
  RiverpodPagesGate riverpodPagesGate(AppConfig config) => config;
}
