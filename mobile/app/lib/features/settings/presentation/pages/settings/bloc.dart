import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/app_theme_mode.dart';
import '../../../domain/use_cases/observe_settings.dart';
import '../../../domain/use_cases/set_device_tag.dart';
import '../../../domain/use_cases/set_theme_mode.dart';

// ignore: prefer-bloc-state-suffix
class SettingsPageBloc extends PageBloc<AppSettings> {
  final SetThemeModeUseCase _setThemeMode;
  final SetDeviceTagUseCase _setDeviceTag;

  factory SettingsPageBloc(
    PageHost pageHost, {
    required ObserveSettingsUseCase observeSettings,
    required SetThemeModeUseCase setThemeMode,
    required SetDeviceTagUseCase setDeviceTag,
  }) {
    final settings = observeSettings();
    return SettingsPageBloc._(settings.value, pageHost, settings, setThemeMode, setDeviceTag);
  }

  SettingsPageBloc._(
    super.initialState,
    super.pageHost,
    ValueStream<AppSettings> settings,
    this._setThemeMode,
    this._setDeviceTag,
  ) {
    disposeBag.subscriptions << settings.listen(emit);
  }

  void setThemeMode(AppThemeMode mode) => _setThemeMode(mode);

  void setDeviceTag(String tag) => _setDeviceTag(tag);
}
