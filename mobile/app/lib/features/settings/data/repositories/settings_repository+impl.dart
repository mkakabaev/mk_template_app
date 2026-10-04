import 'package:app/di/di.dart';
import 'package:app/services/backend_client/client_device_tag.dart';
import 'package:app/services/preferences_storage/preferences_storage.dart';
import 'package:core/core.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  static const _themeModeKey = 'settings.theme_mode';
  static const _deviceTagKey = 'settings.device_tag';

  final PreferencesStorage _storage;
  final ClientDeviceTag _deviceTag;
  final _settingsSubject = BehaviorSubject<AppSettings>.seeded(const AppSettings());
  var _themeModeWrites = Future.value();
  var _deviceTagWrites = Future.value();
  var _initialized = false;

  SettingsRepositoryImpl(this._storage, this._deviceTag);

  @override
  ValueStream<AppSettings> get settings => _settingsSubject.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;

    final storedTheme = await _storage.getString(_themeModeKey);
    final themeMode = AppThemeMode.values.byNameOrNull(storedTheme) ?? .system;

    final storedTag = await _storage.getString(_deviceTagKey);
    _deviceTag.value = storedTag ?? '';
    _settingsSubject.add(AppSettings(themeMode: themeMode, deviceTag: _deviceTag.value));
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

  @override
  Future<void> setDeviceTag(String tag) {
    final write = _deviceTagWrites.then((_) async {
      _deviceTag.value = tag;
      final normalized = _deviceTag.value;
      await _storage.setString(_deviceTagKey, normalized);
      _updateSettings((settings) => settings.copyWith(deviceTag: normalized));
    });

    _deviceTagWrites = write.then<void>((_) {}, onError: (_, _) {});
    return write;
  }
}
