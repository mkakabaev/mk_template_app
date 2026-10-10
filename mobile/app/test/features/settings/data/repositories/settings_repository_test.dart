import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/features/settings/data/repositories/settings_repository+impl.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/services/backend_client/client_device_tag.dart';
import 'package:app/services/preferences_storage/preferences_storage.dart';

void main() {
  const storedKey = 'settings.theme_mode';
  const deviceTagKey = 'settings.device_tag';

  late PreferencesStorage storage;
  late ClientDeviceTag deviceTag;

  setUp(() {
    storage = PreferencesStorage(provider: MemoryKeyValueStorageProvider());
    deviceTag = ClientDeviceTag();
  });

  SettingsRepositoryImpl buildRepository() => SettingsRepositoryImpl(storage, deviceTag);

  test('defaults to system when no preference is stored', () async {
    final repository = buildRepository();

    await repository.initialize();

    expect(repository.settings.value, const AppSettings());
  });

  test('loads a stored theme mode', () async {
    await storage.setString(storedKey, AppThemeMode.dark.name);
    final repository = buildRepository();

    await repository.initialize();

    expect(repository.settings.value.themeMode, AppThemeMode.dark);
  });

  test('persists and emits a changed theme mode', () async {
    final repository = buildRepository();
    await repository.initialize();

    repository.setThemeMode(AppThemeMode.light);
    await repository.settings.firstWhere((settings) => settings.themeMode == AppThemeMode.light);

    expect(repository.settings.value.themeMode, AppThemeMode.light);
    expect(await storage.getString(storedKey), AppThemeMode.light.name);
  });

  test('serializes rapid theme mode changes', () async {
    final provider = _ControlledStorageProvider();
    storage = PreferencesStorage(provider: provider);
    final repository = buildRepository();
    await repository.initialize();

    final lightApplied = repository.settings.firstWhere((settings) => settings.themeMode == AppThemeMode.light);
    final darkApplied = repository.settings.firstWhere((settings) => settings.themeMode == AppThemeMode.dark);
    repository.setThemeMode(AppThemeMode.light);
    repository.setThemeMode(AppThemeMode.dark);
    await Future<void>.delayed(Duration.zero);

    // Each save writes the theme mode and the device tag before the next save starts.
    expect(provider.pendingWrites, hasLength(1));

    provider.completeNextWrite();
    await Future<void>.delayed(Duration.zero);

    expect(provider.pendingWrites, hasLength(1));
    expect(repository.settings.value.themeMode, AppThemeMode.system);

    provider.completeNextWrite();
    await lightApplied;
    await Future<void>.delayed(Duration.zero);

    expect(provider.pendingWrites, hasLength(1));
    expect(repository.settings.value.themeMode, AppThemeMode.light);

    provider.completeNextWrite();
    await Future<void>.delayed(Duration.zero);
    provider.completeNextWrite();
    await darkApplied;

    expect(repository.settings.value.themeMode, AppThemeMode.dark);
    expect(await storage.getString(storedKey), AppThemeMode.dark.name);
  });

  test('defaults to an empty device tag', () async {
    final repository = buildRepository();

    await repository.initialize();

    expect(repository.settings.value.deviceTag, '');
    expect(deviceTag.value, '');
  });

  test('loads a stored device tag', () async {
    await storage.setString(deviceTagKey, 'kitchen');
    final repository = buildRepository();

    await repository.initialize();

    expect(repository.settings.value.deviceTag, 'kitchen');
    expect(deviceTag.value, 'kitchen');
  });

  test('persists a normalized device tag', () async {
    final repository = buildRepository();
    await repository.initialize();

    repository.setDeviceTag('  kitchen\nphone  ');
    await repository.settings.firstWhere((settings) => settings.deviceTag == 'kitchenphone');

    expect(repository.settings.value.deviceTag, 'kitchenphone');
    expect(deviceTag.value, 'kitchenphone');
    expect(await storage.getString(deviceTagKey), 'kitchenphone');
  });

  test('caps a device tag at 64 characters', () async {
    final repository = buildRepository();
    await repository.initialize();

    repository.setDeviceTag('a' * 80);
    await repository.settings.firstWhere((settings) => settings.deviceTag == 'a' * 64);

    expect(repository.settings.value.deviceTag, 'a' * 64);
    expect(deviceTag.value, 'a' * 64);
  });

  test('falls back to system for an invalid stored value', () async {
    await storage.setString(storedKey, 'sepia');
    final repository = buildRepository();

    await repository.initialize();

    expect(repository.settings.value, const AppSettings());
  });
}

final class _ControlledStorageProvider extends MemoryKeyValueStorageProvider {
  final pendingWrites = <Completer<void>>[];

  @override
  Future<void> setValueForKey(String key, Object? value) async {
    final pendingWrite = Completer<void>();
    pendingWrites.add(pendingWrite);
    await pendingWrite.future;
    await super.setValueForKey(key, value);
  }

  void completeNextWrite() {
    pendingWrites.removeAt(0).complete();
  }
}
