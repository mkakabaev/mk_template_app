import 'package:core/core.dart';

import 'package:app/ui/ui.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/app_theme_mode.dart';
import '../../../domain/use_cases/observe_settings.dart';
import '../../../domain/use_cases/set_theme_mode.dart';

class SettingsPageBloc extends PageBloc<AppSettings> {
  final SetThemeModeUseCase _setThemeMode;

  factory SettingsPageBloc(
    PageHost pageHost, {
    required ObserveSettingsUseCase observeSettings,
    required SetThemeModeUseCase setThemeMode,
  }) {
    final settings = observeSettings();
    return SettingsPageBloc._(settings.value, pageHost, settings, setThemeMode);
  }

  SettingsPageBloc._(super.initialState, super.pageHost, ValueStream<AppSettings> settings, this._setThemeMode) {
    disposeBag.subscriptions << settings.listen(emit);
  }

  Future<void> setThemeMode(AppThemeMode mode) => _setThemeMode(mode);
}
