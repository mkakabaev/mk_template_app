import 'dart:async';

import 'package:injectable/injectable.dart';

import 'package:app_storage/app_storage.dart';
import 'package:backend_client/backend_client.dart';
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
  final _saves = StreamController<AppSettings>();
  var _latest = const AppSettings();

  @override
  ValueStream<AppSettings> get settings => _settingsSubject.stream;

  SettingsRepositoryImpl._(this._storage, this._deviceTag) {
    _saves.stream.asyncMap(_save).listen(null);
  }

  @factoryMethod
  @preResolve
  static Future<SettingsRepositoryImpl> create(PreferencesStorage storage, ClientDeviceTag deviceTag) async {
    final repository = SettingsRepositoryImpl._(storage, deviceTag);
    await repository._hydrate();
    return repository;
  }

  @override
  void setThemeMode(AppThemeMode mode) {
    _enqueue(_latest.copyWith(themeMode: mode));
  }

  @override
  void setDeviceTag(String tag) {
    _deviceTag.value = tag;
    _enqueue(_latest.copyWith(deviceTag: _deviceTag.value));
  }

  Future<void> _hydrate() async {
    final storedTheme = await _storage.getString(_themeModeKey);
    final themeMode = AppThemeMode.values.byNameOrNull(storedTheme) ?? .system;
    final storedTag = await _storage.getString(_deviceTagKey);
    _deviceTag.value = storedTag ?? '';
    _publish(AppSettings(themeMode: themeMode, deviceTag: _deviceTag.value));
  }

  void _publish(AppSettings settings) {
    _latest = settings;
    _settingsSubject.addDistinct(settings);
  }

  void _enqueue(AppSettings settings) {
    _latest = settings;
    _saves.add(settings);
  }

  Future<void> _save(AppSettings settings) async {
    try {
      await _storage.setString(_themeModeKey, settings.themeMode.name);
      await _storage.setString(_deviceTagKey, settings.deviceTag);
      _settingsSubject.addDistinct(settings);
    } catch (_) {
      // A failed save must not stop later saves.
    }
  }
}
