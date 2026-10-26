import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../di/di.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/app_theme_mode.dart';
import '../../../domain/use_cases/observe_settings.dart';
import '../../../domain/use_cases/set_device_tag.dart';
import '../../../domain/use_cases/set_theme_mode.dart';

part 'provider.g.dart';

@Riverpod(name: 'appSettings')
class AppSettingsController extends _$AppSettingsController {
  final ObserveSettingsUseCase _observeSettings = getIt();
  final SetThemeModeUseCase _setThemeMode = getIt();
  final SetDeviceTagUseCase _setDeviceTag = getIt();

  @override
  Stream<AppSettings> build() => _observeSettings();

  void setThemeMode(AppThemeMode mode) => _setThemeMode(mode);

  void setDeviceTag(String tag) => _setDeviceTag(tag);
}
