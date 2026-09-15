import 'dart:async';

import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/di/injectable.dart';
import 'package:app/features/app/app.dart';
import 'package:app/navigation/deep_links.dart';
import 'package:core/core.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  configureDependencies();

  LoggerObject.outputs = [const DeveloperLogOutput()];
  Analytics.providers = [const LoggingAnalyticsProvider()];

  // Cold-start URI is awaited inside [DeepLinks.start]; do not block [runApp].
  unawaited(getIt<DeepLinks>().start());
  getIt<StartAppBootstrapUseCase>()();

  runApp(MyApp());
}
