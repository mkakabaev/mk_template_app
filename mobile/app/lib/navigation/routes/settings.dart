import 'package:app/di/di.dart';
import 'package:app/features/settings/settings_ui.dart';

import '../my_route.dart';

@lazySingleton
class SettingsRoute extends MyRoute {
  SettingsRoute() : super(name: 'SettingsRoute', path: '/settings', builder: (_, _) => const SettingsPage());

  void push() => performPush();
}
