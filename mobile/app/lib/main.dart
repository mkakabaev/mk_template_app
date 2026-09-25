import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Analytics.providers = [const LoggingAnalyticsProvider()];

  await getIt<InitializeSettingsUseCase>()();
  await getIt<AppRuntime>().initialize();

  // Cold-start URI is awaited inside [DeepLinks.start]; do not block [runApp].
  unawaited(getIt<DeepLinks>().start());
  getIt<StartAppBootstrapUseCase>()();

  runApp(ProviderScope(child: MyApp()));
}
