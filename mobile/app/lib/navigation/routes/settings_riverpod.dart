import 'package:settings/settings.dart';
import 'package:settings/settings_ui.dart';

import 'package:app/di/di.dart';

import '../route.dart';

@lazySingleton
class SettingsRiverpodRoute extends AppRoute implements SwitchToSettingsRiverpod {
  SettingsRiverpodRoute()
    : super(name: 'SettingsRiverpodRoute', path: '/settings-riverpod', builder: (_, _) => const SettingsPageRiverpod());

  @override
  void push() => performPush();
}
