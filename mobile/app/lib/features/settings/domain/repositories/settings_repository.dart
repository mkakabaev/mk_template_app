import 'package:core/core.dart';

import '../entities/app_settings.dart';
import '../entities/app_theme_mode.dart';

abstract interface class SettingsRepository {
  ValueStream<AppSettings> get settings;

  Future<void> initialize();

  Future<void> setThemeMode(AppThemeMode mode);

  Future<void> setDeviceTag(String tag);
}
