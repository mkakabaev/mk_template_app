import 'package:app/di/di.dart';
import 'package:app/features/settings/settings_ui.dart';

import '../route.dart';

@lazySingleton
class SettingsRoute extends AppRoute {
  SettingsRoute() : super(name: 'SettingsRoute', path: '/settings', builder: (_, _) => const SettingsPage());

  void push() => performPush();
}
