import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_processor/image_processor.dart';

import 'package:app/di/di.dart';
import 'package:app/di/injectable.dart';
import 'package:app/features/app/app.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/navigation/deep_links.dart';
import 'package:core/core.dart';

import 'app.dart';
import 'app_runtime.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  configureDependencies();

  LoggerObject.outputs = [const DeveloperLogOutput()];
  _installUncaughtErrorLogging();
  IsolateImageProcessor.onUnexpectedError = (error, stackTrace) {
    AppLog.error(error, stackTrace, message: 'image_processor');
  };
  Analytics.providers = [const LoggingAnalyticsProvider()];

  await getIt<InitializeSettingsUseCase>()();
  await getIt<AppRuntime>().initialize();

  // Cold-start URI is awaited inside [DeepLinks.start]; do not block [runApp].
  unawaited(getIt<DeepLinks>().start());
  getIt<StartAppBootstrapUseCase>()();

  runApp(ProviderScope(child: MyApp()));
}

void _installUncaughtErrorLogging() {
  final previousFlutterOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    AppLog.error(details.exception, details.stack ?? StackTrace.current, message: 'Flutter framework error');
    if (previousFlutterOnError != null) {
      previousFlutterOnError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  // The binding reports platform errors through [FlutterError.onError], which logs them.
  // When that hook is missing, record the error here. Returning true marks it handled.
  final previousPlatformOnError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    if (previousPlatformOnError != null) {
      previousPlatformOnError(error, stack);
      return true;
    }
    AppLog.error(error, stack);
    return true;
  };
}
