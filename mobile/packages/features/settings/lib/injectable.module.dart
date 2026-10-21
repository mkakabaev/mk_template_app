// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:app_storage/app_storage.dart' as _i646;
import 'package:backend_client/backend_client.dart' as _i18;
import 'package:injectable/injectable.dart' as _i526;
import 'package:settings/src/data/repositories/settings_repository_impl.dart'
    as _i520;
import 'package:settings/src/domain/repositories/settings_repository.dart'
    as _i3;
import 'package:settings/src/domain/use_cases/initialize_settings.dart'
    as _i859;
import 'package:settings/src/domain/use_cases/observe_settings.dart' as _i119;
import 'package:settings/src/domain/use_cases/set_device_tag.dart' as _i1039;
import 'package:settings/src/domain/use_cases/set_theme_mode.dart' as _i120;

class SettingsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i3.SettingsRepository>(() => _i520.SettingsRepositoryImpl(
          gh<_i646.PreferencesStorage>(),
          gh<_i18.ClientDeviceTag>(),
        ));
    gh.factory<_i859.InitializeSettingsUseCase>(
        () => _i859.InitializeSettingsUseCase(gh<_i3.SettingsRepository>()));
    gh.factory<_i119.ObserveSettingsUseCase>(
        () => _i119.ObserveSettingsUseCase(gh<_i3.SettingsRepository>()));
    gh.factory<_i1039.SetDeviceTagUseCase>(
        () => _i1039.SetDeviceTagUseCase(gh<_i3.SettingsRepository>()));
    gh.factory<_i120.SetThemeModeUseCase>(
        () => _i120.SetThemeModeUseCase(gh<_i3.SettingsRepository>()));
  }
}
