import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/services/preferences_storage/preferences_storage.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  static const _themeModeKey = 'settings.theme_mode';

  final PreferencesStorage _storage;
  final _settingsSubject = BehaviorSubject<AppSettings>.seeded(const AppSettings());
  Future<void> _themeModeWrites = Future.value();
  var _initialized = false;

  SettingsRepositoryImpl(this._storage);

  @override
  ValueStream<AppSettings> get settings => _settingsSubject.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;

    final storedValue = await _storage.getString(_themeModeKey);
    final mode = AppThemeMode.values.where((value) => value.name == storedValue).firstOrNull;
    _settingsSubject.add(AppSettings(themeMode: mode ?? AppThemeMode.system));
  }

  void _updateSettings(AppSettings Function(AppSettings settings) updater) {
    _settingsSubject.addDistinct(updater(_settingsSubject.value));
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) {
    final write = _themeModeWrites.then((_) async {
      await _storage.setString(_themeModeKey, mode.name);
      _updateSettings((settings) => settings.copyWith(themeMode: mode));
    });
    _themeModeWrites = write.then<void>((_) {}, onError: (_, _) {});
    return write;
  }
}
