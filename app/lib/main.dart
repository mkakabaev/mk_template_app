import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/di/di.dart';
import 'package:app/di/injectable.dart';
import 'package:app/features/app/app.dart';
import 'package:app/navigation/deep_links.dart';

import 'app.dart';
import 'flavors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  F.appFlavor = Flavor.values.firstWhere((element) => element.name == appFlavor);

  configureDependencies();

  getIt<DeepLinks>().start();
  getIt<StartAppBootstrapUseCase>()();

  runApp(MyApp());
}
