// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:app/features/app/data/repositories/app_bootstrap_repository+impl.dart'
    as _i519;
import 'package:app/features/app/domain/repositories/app_bootstrap_repository.dart'
    as _i816;
import 'package:app/features/app/domain/use_cases/get_app_bootstrap_state.dart'
    as _i992;
import 'package:app/features/auth/auth.dart' as _i489;
import 'package:app/features/auth/data/repositories/auth_repository+impl.dart'
    as _i158;
import 'package:app/features/auth/domain/repositories/auth_repository.dart'
    as _i765;
import 'package:app/features/auth/domain/use_cases/get_auth_session.dart'
    as _i81;
import 'package:app/features/auth/domain/use_cases/get_credentials_hint.dart'
    as _i989;
import 'package:app/features/auth/domain/use_cases/initialize_auth_session.dart'
    as _i487;
import 'package:app/features/auth/domain/use_cases/sign_in_use_case.dart'
    as _i409;
import 'package:app/features/auth/domain/use_cases/sign_out_use_case.dart'
    as _i416;
import 'package:app/features/auth/domain/use_cases/sign_up_use_case.dart'
    as _i925;
import 'package:app/features/comments/data/repositories/comments_repository+impl.dart'
    as _i1021;
import 'package:app/features/comments/domain/repositories/comments_repository.dart'
    as _i240;
import 'package:app/features/comments/domain/use_cases/get_comments_for_post.dart'
    as _i292;
import 'package:app/features/posts/data/repositories/posts_repository+impl.dart'
    as _i466;
import 'package:app/features/posts/domain/repositories/posts_repository.dart'
    as _i829;
import 'package:app/features/posts/domain/use_cases/get_my_posts.dart' as _i964;
import 'package:app/features/posts/domain/use_cases/reload_my_posts.dart'
    as _i353;
import 'package:app/features/users/data/repositories/users_repository+impl.dart'
    as _i415;
import 'package:app/features/users/domain/repositories/users_repository.dart'
    as _i83;
import 'package:app/features/users/domain/use_cases/get_my_user.dart' as _i983;
import 'package:app/features/users/domain/use_cases/reload_my_user.dart'
    as _i910;
import 'package:app/features/users/users.dart' as _i568;
import 'package:app/navigation/deep_links.dart' as _i637;
import 'package:app/router.dart' as _i735;
import 'package:app/services/api_client/api_client.dart' as _i595;
import 'package:app/services/secure_storage/secure_storage.dart' as _i339;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i735.PostCommentsRoute>(() => _i735.PostCommentsRoute());
    gh.lazySingleton<_i735.UserProfileRoute>(() => _i735.UserProfileRoute());
    gh.lazySingleton<_i735.LaunchRoute>(() => _i735.LaunchRoute());
    gh.lazySingleton<_i735.BadRoutePageRoute>(() => _i735.BadRoutePageRoute());
    gh.lazySingleton<_i735.SignInRoute>(() => _i735.SignInRoute());
    gh.lazySingleton<_i735.SignUpRoute>(() => _i735.SignUpRoute());
    gh.lazySingleton<_i735.HomeRoute>(() => _i735.HomeRoute());
    gh.lazySingleton<_i595.ApiClient>(() => _i595.ApiClient());
    gh.lazySingleton<_i339.SecureStorage>(() => _i339.SecureStorage());
    gh.lazySingleton<_i735.PostsRoute>(
      () => _i735.PostsRoute(gh<_i735.PostCommentsRoute>()),
    );
    gh.lazySingleton<_i765.AuthRepository>(
      () => _i158.AuthRepositoryImpl(
        gh<_i595.ApiClient>(),
        gh<_i339.SecureStorage>(),
      ),
    );
    gh.lazySingleton<_i240.CommentsRepository>(
      () => _i1021.CommentsRepositoryImpl(gh<_i595.ApiClient>()),
    );
    gh.factory<_i81.GetAuthSessionUseCase>(
      () => _i81.GetAuthSessionUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i989.GetCredentialsHintUseCase>(
      () => _i989.GetCredentialsHintUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i487.InitializeAuthSessionUseCase>(
      () => _i487.InitializeAuthSessionUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i409.SignInUseCase>(
      () => _i409.SignInUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i416.SignOutUseCase>(
      () => _i416.SignOutUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i925.SignUpUseCase>(
      () => _i925.SignUpUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i292.GetCommentsForPostUseCase>(
      () => _i292.GetCommentsForPostUseCase(gh<_i240.CommentsRepository>()),
    );
    gh.lazySingleton<_i637.DeepLinks>(
      () => _i637.DeepLinks(gh<_i489.GetAuthSessionUseCase>()),
    );
    gh.lazySingleton<_i83.UsersRepository>(
      () => _i415.UsersRepositoryImpl(
        gh<_i595.ApiClient>(),
        gh<_i489.GetAuthSessionUseCase>(),
      ),
    );
    gh.factory<_i983.GetMyUserUseCase>(
      () => _i983.GetMyUserUseCase(gh<_i83.UsersRepository>()),
    );
    gh.factory<_i910.ReloadMyUserUseCase>(
      () => _i910.ReloadMyUserUseCase(gh<_i83.UsersRepository>()),
    );
    gh.lazySingleton<_i816.AppBootstrapRepository>(
      () => _i519.AppBootstrapRepositoryImpl(
        gh<_i489.InitializeAuthSessionUseCase>(),
        gh<_i568.ReloadMyUserUseCase>(),
      ),
    );
    gh.lazySingleton<_i829.PostsRepository>(
      () => _i466.PostsRepositoryImpl(
        gh<_i595.ApiClient>(),
        gh<_i568.GetMyUserUseCase>(),
      ),
    );
    gh.factory<_i964.GetMyPostsUseCase>(
      () => _i964.GetMyPostsUseCase(gh<_i829.PostsRepository>()),
    );
    gh.factory<_i353.ReloadMyPostsUseCase>(
      () => _i353.ReloadMyPostsUseCase(gh<_i829.PostsRepository>()),
    );
    gh.factory<_i992.GetAppBootstrapStateUseCase>(
      () =>
          _i992.GetAppBootstrapStateUseCase(gh<_i816.AppBootstrapRepository>()),
    );
    return this;
  }
}
