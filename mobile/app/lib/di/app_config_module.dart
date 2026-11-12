import 'package:flutter/services.dart';

import 'package:app/app_config.dart';
import 'package:backend_client/backend_client.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:ui/ui.dart';

@module
abstract class AppConfigModule() {
  AppConfig appConfig() {
    final flavor = Flavor.fromName(appFlavor);
    if (flavor.name != appFlavor) {
      AppLog.error(
        StateError('Unknown flavor "$appFlavor"'),
        StackTrace.current,
        message: 'Falling back to the "${flavor.name}" flavor',
      );
    }
    return AppConfig.fromFlavor(flavor);
  }

  @lazySingleton
  BackendClientConfig backendClientConfig(AppConfig config) => config.backendClient;

  @lazySingleton
  RiverpodPagesGate riverpodPagesGate(AppConfig config) => config;
}
