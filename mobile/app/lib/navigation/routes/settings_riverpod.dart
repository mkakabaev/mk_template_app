import 'package:app/di/di.dart';
import 'package:settings/settings.dart';
import 'package:settings/settings_ui.dart';

import '../route.dart';

@lazySingleton
class SettingsRiverpodRoute extends AppRoute with ParameterlessRoute implements SwitchToSettingsRiverpod {
  SettingsRiverpodRoute()
    : super(name: 'SettingsRiverpodRoute', path: '/settings-riverpod', builder: (_, _) => const SettingsPageRiverpod());
}
