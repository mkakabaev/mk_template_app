import 'package:core/core.dart';
import 'package:settings/settings.dart';
import 'package:ui/ui.dart';

class FakeRiverpodPagesGate implements RiverpodPagesGate {
  FakeRiverpodPagesGate({this.shouldShowRiverpodPages = true});

  @override
  final bool shouldShowRiverpodPages;
}

class FakeObserveSettingsUseCase implements ObserveSettingsUseCase {
  FakeObserveSettingsUseCase(this.settings);

  final ValueStream<AppSettings> settings;

  @override
  ValueStream<AppSettings> call() => settings;
}

class FakeSetDeviceTagUseCase implements SetDeviceTagUseCase {
  FakeSetDeviceTagUseCase(this.onSet);

  final void Function(String tag) onSet;
  final calls = <String>[];

  @override
  void call(String tag) {
    calls.add(tag);
    onSet(tag);
  }
}

class FakeSetThemeModeUseCase implements SetThemeModeUseCase {
  FakeSetThemeModeUseCase(this.onSet);

  final void Function(AppThemeMode mode) onSet;
  final calls = <AppThemeMode>[];

  @override
  void call(AppThemeMode mode) {
    calls.add(mode);
    onSet(mode);
  }
}
