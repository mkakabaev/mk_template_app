import 'package:core/core.dart';
import 'package:settings/settings.dart';

class FakeObserveSettingsUseCase(final ValueStream<AppSettings> settings) implements ObserveSettingsUseCase {
  @override
  ValueStream<AppSettings> call() => settings;
}

class FakeSetDeviceTagUseCase(final void Function(String tag) onSet) implements SetDeviceTagUseCase {
  final calls = <String>[];

  @override
  void call(String tag) {
    calls.add(tag);
    onSet(tag);
  }
}

class FakeSetThemeModeUseCase(final void Function(AppThemeMode mode) onSet) implements SetThemeModeUseCase {
  final calls = <AppThemeMode>[];

  @override
  void call(AppThemeMode mode) {
    calls.add(mode);
    onSet(mode);
  }
}
