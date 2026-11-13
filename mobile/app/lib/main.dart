import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_processor/image_processor.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/di/di.dart';
import 'package:app/di/injectable.dart';
import 'package:app/features/app/app.dart';
import 'package:app/navigation/deep_links.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  _setupLogsErrorsAndAnalytics();

  await configureDependencies();

  unawaited(getIt<DeepLinks>().start());

  getIt<StartAppBootstrapUseCase>()();

  runApp(ProviderScope(retry: skipAppErrorRetry, child: App()));
}

void _setupLogsErrorsAndAnalytics() {
  AppLog.addOutput(const DeveloperLogOutput());
  _installErrorLogging();
  Analytics.addProvider(const LoggingAnalyticsProvider());
}

void _installErrorLogging() {
  IsolateImageProcessor.onUnexpectedError = (error, stackTrace) {
    AppLog.error(error, stackTrace, message: '<image_processor> unexpected error');
  };

  final previousFlutterOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    AppLog.error(details.exception, details.stack ?? StackTrace.current, message: 'Flutter framework error');
    if (previousFlutterOnError != null) {
      previousFlutterOnError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  // Root-isolate errors are not forwarded to [FlutterError.onError], so log them here.
  // An earlier handler still runs; its return value decides the engine fallback.
  final previousPlatformOnError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLog.error(error, stack, message: 'Uncaught error');
    if (previousPlatformOnError != null) {
      return previousPlatformOnError(error, stack);
    }
    return true;
  };
}
