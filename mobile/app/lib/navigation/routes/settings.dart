import 'package:app/di/di.dart';
import 'package:settings/settings_ui.dart';
import 'package:users/users.dart';

import '../route.dart';

@lazySingleton
class SettingsRoute extends AppRoute with ParameterlessRoute implements OpenSettings {
  SettingsRoute() : super(name: 'SettingsRoute', path: '/settings', builder: (_, _) => const SettingsPage());
}
