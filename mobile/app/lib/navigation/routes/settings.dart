import 'package:settings/settings_ui.dart';
import 'package:users/users.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class SettingsRoute extends AppRoute implements OpenSettings {
  SettingsRoute() : super(name: 'SettingsRoute', path: '/settings', builder: (_, _) => const SettingsPage());

  @override
  void push() => performPush();
}
