import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/features/settings/data/repositories/settings_repository+impl.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/services/preferences_storage/preferences_storage.dart';

void main() {
  const storedKey = 'settings.theme_mode';

  late PreferencesStorage storage;

  setUp(() {
    storage = PreferencesStorage(provider: MemoryKeyValueStorageProvider());
  });

  SettingsRepositoryImpl buildRepository() => SettingsRepositoryImpl(storage);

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

    await repository.setThemeMode(AppThemeMode.light);

    expect(repository.settings.value.themeMode, AppThemeMode.light);
    expect(await storage.getString(storedKey), AppThemeMode.light.name);
  });

  test('serializes rapid theme mode changes', () async {
    final provider = _ControlledStorageProvider();
    storage = PreferencesStorage(provider: provider);
    final repository = buildRepository();
    await repository.initialize();

    final firstWrite = repository.setThemeMode(AppThemeMode.light);
    final secondWrite = repository.setThemeMode(AppThemeMode.dark);
    await Future<void>.delayed(Duration.zero);

    expect(provider.pendingWrites, hasLength(1));

    provider.completeNextWrite();
    await firstWrite;
    await Future<void>.delayed(Duration.zero);

    expect(provider.pendingWrites, hasLength(1));
    expect(repository.settings.value.themeMode, AppThemeMode.light);

    provider.completeNextWrite();
    await secondWrite;

    expect(repository.settings.value.themeMode, AppThemeMode.dark);
    expect(await storage.getString(storedKey), AppThemeMode.dark.name);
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
