import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:core/core.dart';
import 'package:settings/di/di.dart';
import 'package:settings/settings.dart';
import 'package:settings/settings_ui.dart';
import 'package:ui/ui.dart';

import '../../../support/fakes/settings_fakes.dart';
import '../../../support/pump_page.dart';
import '../../../support/test_get_it.dart';

void main() {
  late BehaviorSubject<AppSettings> settings;
  late FakeSetThemeModeUseCase setThemeMode;
  late FakeSetDeviceTagUseCase setDeviceTag;

  setUp(() async {
    await resetTestGetIt();
    settings = BehaviorSubject.seeded(const AppSettings(), sync: true);
    setThemeMode = FakeSetThemeModeUseCase((mode) => settings.add(settings.value.copyWith(themeMode: mode)));
    setDeviceTag = FakeSetDeviceTagUseCase((tag) => settings.add(settings.value.copyWith(deviceTag: tag)));
    getIt
      ..registerSingleton<RiverpodPagesGate>(FakeRiverpodPagesGate())
      ..registerSingleton<SwitchToSettingsRiverpod>(_NoopSwitchToSettingsRiverpod())
      ..registerSingleton<ObserveSettingsUseCase>(FakeObserveSettingsUseCase(settings))
      ..registerSingleton<SetThemeModeUseCase>(setThemeMode)
      ..registerSingleton<SetDeviceTagUseCase>(setDeviceTag);
  });

  tearDown(() async {
    await resetTestGetIt();
    await settings.close();
  });

  testWidgets('shows all appearance choices', (tester) async {
    await pumpPage(tester, const SettingsPage());

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Device tag'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
  });

  testWidgets('shows Russian translations when Russian is selected', (tester) async {
    await pumpPage(tester, const SettingsPage(), locale: const Locale('ru'));

    expect(find.text('Оформление'), findsOneWidget);
    expect(find.text('Метка устройства'), findsOneWidget);
    expect(find.text('Светлая'), findsOneWidget);
    expect(find.text('Тёмная'), findsOneWidget);
    expect(find.text('Системная'), findsOneWidget);
  });

  testWidgets('applies a selection immediately', (tester) async {
    await pumpPage(tester, const SettingsPage());

    await tester.tap(find.text('Dark'));
    await tester.pump();

    expect(setThemeMode.calls, [AppThemeMode.dark]);
    expect(settings.value.themeMode, AppThemeMode.dark);
  });

  testWidgets('saves the device tag when editing finishes', (tester) async {
    await pumpPage(tester, const SettingsPage());

    await tester.enterText(find.byType(TextField), 'kitchen');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(setDeviceTag.calls, ['kitchen']);
    expect(settings.value.deviceTag, 'kitchen');
  });
}

class _NoopSwitchToSettingsRiverpod implements SwitchToSettingsRiverpod {
  @override
  void push() {}
}
