import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/di/di.dart';

import 'app.dart';
import 'flavors.dart';

void main() {
  F.appFlavor = Flavor.values.firstWhere((element) => element.name == appFlavor);

  configureDependencies();

  runApp(const App());
}
