// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:app_storage/app_storage.dart' as _i646;
import 'package:auth/src/data/repositories/auth_repository_impl.dart' as _i402;
import 'package:auth/src/domain/repositories/auth_repository.dart' as _i126;
import 'package:auth/src/domain/use_cases/get_credentials_hint.dart' as _i821;
import 'package:auth/src/domain/use_cases/initialize_auth_session.dart'
    as _i456;
import 'package:auth/src/domain/use_cases/observe_auth_session.dart' as _i788;
import 'package:auth/src/domain/use_cases/sign_in.dart' as _i54;
import 'package:auth/src/domain/use_cases/sign_out.dart' as _i528;
import 'package:auth/src/domain/use_cases/sign_up.dart' as _i292;
import 'package:backend_client/backend_client.dart' as _i18;
import 'package:injectable/injectable.dart' as _i526;

class AuthPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i126.AuthRepository>(() => _i402.AuthRepositoryImpl(
          gh<_i18.ApiClient>(),
          gh<_i18.BackendSession>(),
          gh<_i646.SecureStorage>(),
        ));
    gh.factory<_i821.GetCredentialsHintUseCase>(
        () => _i821.GetCredentialsHintUseCase(gh<_i126.AuthRepository>()));
    gh.factory<_i456.InitializeAuthSessionUseCase>(
        () => _i456.InitializeAuthSessionUseCase(gh<_i126.AuthRepository>()));
    gh.factory<_i788.ObserveAuthSessionUseCase>(
        () => _i788.ObserveAuthSessionUseCase(gh<_i126.AuthRepository>()));
    gh.factory<_i54.SignInUseCase>(
        () => _i54.SignInUseCase(gh<_i126.AuthRepository>()));
    gh.factory<_i528.SignOutUseCase>(
        () => _i528.SignOutUseCase(gh<_i126.AuthRepository>()));
    gh.factory<_i292.SignUpUseCase>(
        () => _i292.SignUpUseCase(gh<_i126.AuthRepository>()));
  }
}
