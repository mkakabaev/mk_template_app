import 'package:core/core.dart';

import 'package:app/features/settings/settings.dart';

class FakeObserveSettingsUseCase implements ObserveSettingsUseCase {
  FakeObserveSettingsUseCase(this.settings);

  final ValueStream<AppSettings> settings;

  @override
  ValueStream<AppSettings> call() => settings;
}

class FakeSetThemeModeUseCase implements SetThemeModeUseCase {
  FakeSetThemeModeUseCase(this.onSet);

  final Future<void> Function(AppThemeMode mode) onSet;
  final calls = <AppThemeMode>[];

  @override
  Future<void> call(AppThemeMode mode) {
    calls.add(mode);
    return onSet(mode);
  }
}
