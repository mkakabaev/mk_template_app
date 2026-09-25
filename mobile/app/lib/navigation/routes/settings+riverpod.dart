import 'package:app/di/di.dart';
import 'package:app/features/settings/settings_ui.dart';

import '../my_route.dart';

@lazySingleton
class SettingsRiverpodRoute extends MyRoute {
  SettingsRiverpodRoute()
    : super(name: 'SettingsRiverpodRoute', path: '/settings-riverpod', builder: (_, _) => const SettingsPageRiverpod());

  void push() => performPush();
}
