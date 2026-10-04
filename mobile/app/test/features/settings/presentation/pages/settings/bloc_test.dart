import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/settings/presentation/pages/settings/bloc.dart';
import 'package:app/features/settings/settings.dart';

import '../../../../../support/fakes/settings_fakes.dart';
import '../../../../../support/recording_page_host.dart';

void main() {
  late BehaviorSubject<AppSettings> settings;
  late FakeSetThemeModeUseCase setThemeMode;
  late FakeSetDeviceTagUseCase setDeviceTag;
  late SettingsPageBloc bloc;

  setUp(() {
    settings = BehaviorSubject.seeded(const AppSettings(), sync: true);
    setThemeMode = FakeSetThemeModeUseCase((mode) async => settings.add(settings.value.copyWith(themeMode: mode)));
    setDeviceTag = FakeSetDeviceTagUseCase((tag) async => settings.add(settings.value.copyWith(deviceTag: tag)));
    bloc = SettingsPageBloc(
      RecordingPageHost(),
      observeSettings: FakeObserveSettingsUseCase(settings),
      setThemeMode: setThemeMode,
      setDeviceTag: setDeviceTag,
    );
  });

  tearDown(() async {
    await bloc.close();
    await settings.close();
  });

  test('starts with and follows the current theme mode', () {
    expect(bloc.state, const AppSettings());

    settings.add(const AppSettings(themeMode: AppThemeMode.dark));

    expect(bloc.state.themeMode, AppThemeMode.dark);
  });

  test('sets the selected theme mode', () async {
    await bloc.setThemeMode(AppThemeMode.light);

    expect(setThemeMode.calls, [AppThemeMode.light]);
    expect(bloc.state.themeMode, AppThemeMode.light);
  });
}
