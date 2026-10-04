import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/di/di.dart';
import 'package:app/features/settings/presentation/pages/settings_riverpod/page.dart';
import 'package:app/features/settings/settings.dart';

import '../../../../../support/fakes/settings_fakes.dart';
import '../../../../../support/pump_page.dart';
import '../../../../../support/test_get_it.dart';

void main() {
  late BehaviorSubject<AppSettings> settings;
  late FakeSetThemeModeUseCase setThemeMode;
  late FakeSetDeviceTagUseCase setDeviceTag;

  setUp(() async {
    await resetTestGetIt();
    settings = BehaviorSubject.seeded(const AppSettings(), sync: true);
    setThemeMode = FakeSetThemeModeUseCase((mode) async => settings.add(settings.value.copyWith(themeMode: mode)));
    setDeviceTag = FakeSetDeviceTagUseCase((tag) async => settings.add(settings.value.copyWith(deviceTag: tag)));
    getIt
      ..registerSingleton<ObserveSettingsUseCase>(FakeObserveSettingsUseCase(settings))
      ..registerSingleton<SetThemeModeUseCase>(setThemeMode)
      ..registerSingleton<SetDeviceTagUseCase>(setDeviceTag);
  });

  tearDown(() async {
    await resetTestGetIt();
    await settings.close();
  });

  testWidgets('shows the current theme from the settings stream', (tester) async {
    await pumpPage(tester, const ProviderScope(child: SettingsPageRiverpod()));
    await tester.pump();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Device tag'), findsOneWidget);
    expect(
      tester.widget<RadioGroup<AppThemeMode>>(find.byType(RadioGroup<AppThemeMode>)).groupValue,
      AppThemeMode.system,
    );

    settings.add(const AppSettings(themeMode: AppThemeMode.light));
    await tester.pump();

    expect(
      tester.widget<RadioGroup<AppThemeMode>>(find.byType(RadioGroup<AppThemeMode>)).groupValue,
      AppThemeMode.light,
    );
  });

  testWidgets('applies a selection immediately', (tester) async {
    await pumpPage(tester, const ProviderScope(child: SettingsPageRiverpod()));
    await tester.pump();

    await tester.tap(find.text('Dark'));
    await tester.pump();

    expect(setThemeMode.calls, [AppThemeMode.dark]);
    expect(settings.value.themeMode, AppThemeMode.dark);
    expect(
      tester.widget<RadioGroup<AppThemeMode>>(find.byType(RadioGroup<AppThemeMode>)).groupValue,
      AppThemeMode.dark,
    );
  });
}
