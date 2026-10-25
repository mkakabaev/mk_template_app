// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:auth/auth.dart' as _i662;
import 'package:backend_client/backend_client.dart' as _i18;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_store/local_store.dart' as _i127;
import 'package:users/src/data/repositories/users_repository_impl.dart'
    as _i137;
import 'package:users/src/domain/repositories/users_repository.dart' as _i118;
import 'package:users/src/domain/use_cases/get_my_user.dart' as _i450;
import 'package:users/src/domain/use_cases/observe_my_user.dart' as _i114;
import 'package:users/src/domain/use_cases/observe_user.dart' as _i763;
import 'package:users/src/domain/use_cases/observe_users.dart' as _i773;
import 'package:users/src/domain/use_cases/reload_my_user.dart' as _i138;
import 'package:users/src/domain/use_cases/reload_users.dart' as _i780;

class UsersPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i118.UsersRepository>(() => _i137.UsersRepositoryImpl(
          gh<_i18.ApiClient>(),
          gh<_i127.LocalStore>(),
          gh<_i662.ObserveAuthSessionUseCase>(),
        ));
    gh.factory<_i450.GetMyUserUseCase>(
        () => _i450.GetMyUserUseCase(gh<_i118.UsersRepository>()));
    gh.factory<_i114.ObserveMyUserUseCase>(
        () => _i114.ObserveMyUserUseCase(gh<_i118.UsersRepository>()));
    gh.factory<_i763.ObserveUserUseCase>(
        () => _i763.ObserveUserUseCase(gh<_i118.UsersRepository>()));
    gh.factory<_i773.ObserveUsersUseCase>(
        () => _i773.ObserveUsersUseCase(gh<_i118.UsersRepository>()));
    gh.factory<_i138.ReloadMyUserUseCase>(
        () => _i138.ReloadMyUserUseCase(gh<_i118.UsersRepository>()));
    gh.factory<_i780.ReloadUsersUseCase>(
        () => _i780.ReloadUsersUseCase(gh<_i118.UsersRepository>()));
  }
}
