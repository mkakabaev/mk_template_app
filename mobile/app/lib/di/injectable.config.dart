// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:app/app_config.dart' as _i433;
import 'package:app/di/app_config_module.dart' as _i43;
import 'package:app/di/app_runtime_module.dart' as _i1055;
import 'package:app/di/backend_client_module.dart' as _i400;
import 'package:app/di/local_store_module.dart' as _i42;
import 'package:app/di/navigation_ports_module.dart' as _i585;
import 'package:app/di/storage_module.dart' as _i399;
import 'package:app/features/app/app.dart' as _i901;
import 'package:app/features/app/data/repositories/app_bootstrap_repository_impl.dart'
    as _i773;
import 'package:app/features/app/domain/repositories/app_bootstrap_repository.dart'
    as _i816;
import 'package:app/features/app/domain/use_cases/start_app_bootstrap.dart'
    as _i62;
import 'package:app/features/app/domain/use_cases/wait_for_app_bootstrap.dart'
    as _i995;
import 'package:app/navigation/auth_router_gate.dart' as _i416;
import 'package:app/navigation/deep_link_source.dart' as _i824;
import 'package:app/navigation/deep_links.dart' as _i637;
import 'package:app/navigation/routes/bad_route_page.dart' as _i328;
import 'package:app/navigation/routes/comments_riverpod.dart' as _i686;
import 'package:app/navigation/routes/home.dart' as _i344;
import 'package:app/navigation/routes/launch.dart' as _i867;
import 'package:app/navigation/routes/post_comments.dart' as _i945;
import 'package:app/navigation/routes/posts.dart' as _i828;
import 'package:app/navigation/routes/posts_riverpod.dart' as _i81;
import 'package:app/navigation/routes/settings.dart' as _i829;
import 'package:app/navigation/routes/settings_riverpod.dart' as _i584;
import 'package:app/navigation/routes/sign_in.dart' as _i95;
import 'package:app/navigation/routes/sign_in_riverpod.dart' as _i863;
import 'package:app/navigation/routes/sign_up.dart' as _i232;
import 'package:app/navigation/routes/user_posts.dart' as _i868;
import 'package:app/navigation/routes/user_profile.dart' as _i528;
import 'package:app/navigation/routes/users.dart' as _i691;
import 'package:app/services/image_service/image_service.dart' as _i666;
import 'package:app/services/image_service/image_service_impl.dart' as _i970;
import 'package:app_runtime/app_runtime.dart' as _i222;
import 'package:app_storage/app_storage.dart' as _i646;
import 'package:auth/auth.dart' as _i662;
import 'package:auth/di/injectable.module.dart' as _i76;
import 'package:backend_client/backend_client.dart' as _i18;
import 'package:comments/comments.dart' as _i77;
import 'package:comments/di/injectable.module.dart' as _i899;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_store/local_store.dart' as _i127;
import 'package:posts/di/injectable.module.dart' as _i908;
import 'package:posts/posts.dart' as _i525;
import 'package:reachability/di/injectable.module.dart' as _i889;
import 'package:reachability/reachability.dart' as _i657;
import 'package:settings/di/injectable.module.dart' as _i902;
import 'package:settings/settings.dart' as _i133;
import 'package:ui/ui.dart' as _i680;
import 'package:users/di/injectable.module.dart' as _i138;
import 'package:users/users.dart' as _i378;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i889.ReachabilityPackageModule().init(gh);
    await _i76.AuthPackageModule().init(gh);
    await _i138.UsersPackageModule().init(gh);
    await _i908.PostsPackageModule().init(gh);
    await _i899.CommentsPackageModule().init(gh);
    final appConfigModule = _$AppConfigModule();
    final appRuntimeModule = _$AppRuntimeModule();
    final backendClientModule = _$BackendClientModule();
    final storageModule = _$StorageModule();
    final navigationPortsModule = _$NavigationPortsModule();
    final localStoreModule = _$LocalStoreModule();
    gh.lazySingleton<_i433.AppConfig>(() => appConfigModule.appConfig());
    await gh.lazySingletonAsync<_i222.AppRuntime>(
      () => appRuntimeModule.appRuntime(),
      preResolve: true,
    );
    gh.lazySingleton<_i18.BackendSession>(
      () => backendClientModule.backendSession(),
    );
    gh.lazySingleton<_i18.ClientDeviceTag>(
      () => backendClientModule.clientDeviceTag(),
    );
    gh.lazySingleton<_i646.SecureStorage>(() => storageModule.secureStorage());
    gh.lazySingleton<_i646.PreferencesStorage>(
      () => storageModule.preferencesStorage(),
    );
    gh.lazySingleton<_i328.BadRoutePageRoute>(() => _i328.BadRoutePageRoute());
    gh.lazySingleton<_i686.CommentsRiverpodRoute>(
      () => _i686.CommentsRiverpodRoute(),
    );
    gh.lazySingleton<_i867.LaunchRoute>(() => _i867.LaunchRoute());
    gh.lazySingleton<_i945.PostCommentsRoute>(() => _i945.PostCommentsRoute());
    gh.lazySingleton<_i829.SettingsRoute>(() => _i829.SettingsRoute());
    gh.lazySingleton<_i584.SettingsRiverpodRoute>(
      () => _i584.SettingsRiverpodRoute(),
    );
    gh.lazySingleton<_i95.SignInRoute>(() => _i95.SignInRoute());
    gh.lazySingleton<_i863.SignInRiverpodRoute>(
      () => _i863.SignInRiverpodRoute(),
    );
    gh.lazySingleton<_i232.SignUpRoute>(() => _i232.SignUpRoute());
    gh.lazySingleton<_i868.UserPostsRoute>(() => _i868.UserPostsRoute());
    gh.lazySingleton<_i528.UserProfileRoute>(() => _i528.UserProfileRoute());
    gh.lazySingleton<_i824.DeepLinkSource>(
      () => _i824.AppLinksDeepLinkSource(),
    );
    gh.lazySingleton<_i378.OpenUserPosts>(
      () => navigationPortsModule.openUserPosts(gh<_i868.UserPostsRoute>()),
    );
    gh.lazySingleton<_i691.UsersRoute>(
      () => _i691.UsersRoute(gh<_i868.UserPostsRoute>()),
    );
    gh.lazySingleton<_i662.OpenSignIn>(
      () => navigationPortsModule.openSignIn(gh<_i95.SignInRoute>()),
    );
    gh.lazySingleton<_i666.ImageService>(() => _i970.ImageServiceImpl());
    gh.lazySingleton<_i828.PostsRoute>(
      () => _i828.PostsRoute(gh<_i945.PostCommentsRoute>()),
    );
    gh.lazySingleton<_i662.SwitchToSignInRiverpod>(
      () => navigationPortsModule.switchToSignInRiverpod(
        gh<_i863.SignInRiverpodRoute>(),
      ),
    );
    gh.lazySingleton<_i127.LocalStore>(
      () => localStoreModule.localStore(
        gh<_i433.AppConfig>(),
        gh<_i222.AppRuntime>(),
      ),
    );
    gh.lazySingleton<_i637.DeepLinks>(
      () => _i637.DeepLinks(
        gh<_i662.ObserveAuthSessionUseCase>(),
        gh<_i95.SignInRoute>(),
        gh<_i232.SignUpRoute>(),
        gh<_i824.DeepLinkSource>(),
      ),
    );
    gh.lazySingleton<_i378.OpenSettings>(
      () => navigationPortsModule.openSettings(gh<_i829.SettingsRoute>()),
    );
    gh.lazySingleton<_i662.OpenSignUp>(
      () => navigationPortsModule.openSignUp(gh<_i232.SignUpRoute>()),
    );
    gh.lazySingleton<_i525.OpenPostComments>(
      () =>
          navigationPortsModule.openPostComments(gh<_i945.PostCommentsRoute>()),
    );
    gh.lazySingleton<_i81.PostsRiverpodRoute>(
      () => _i81.PostsRiverpodRoute(gh<_i686.CommentsRiverpodRoute>()),
    );
    gh.lazySingleton<_i525.OpenPostCommentsRiverpod>(
      () => navigationPortsModule.openPostCommentsRiverpod(
        gh<_i686.CommentsRiverpodRoute>(),
      ),
    );
    gh.lazySingleton<_i77.SwitchToCommentsRiverpod>(
      () => navigationPortsModule.switchToCommentsRiverpod(
        gh<_i686.CommentsRiverpodRoute>(),
      ),
    );
    gh.lazySingleton<_i18.BackendClientConfig>(
      () => appConfigModule.backendClientConfig(gh<_i433.AppConfig>()),
    );
    gh.lazySingleton<_i680.RiverpodPagesGate>(
      () => appConfigModule.riverpodPagesGate(gh<_i433.AppConfig>()),
    );
    gh.lazySingleton<_i344.HomeRoute>(
      () => _i344.HomeRoute(gh<_i828.PostsRoute>()),
    );
    gh.lazySingleton<_i133.SwitchToSettingsRiverpod>(
      () => navigationPortsModule.switchToSettingsRiverpod(
        gh<_i584.SettingsRiverpodRoute>(),
      ),
    );
    gh.lazySingleton<_i816.AppBootstrapRepository>(
      () => _i773.AppBootstrapRepositoryImpl(
        gh<_i662.InitializeAuthSessionUseCase>(),
        gh<_i378.ReloadMyUserUseCase>(),
        gh<_i657.WaitForReachabilityUseCase>(),
      ),
    );
    gh.lazySingleton<_i18.RealtimeClient>(
      () => backendClientModule.realtimeClient(
        gh<_i18.BackendClientConfig>(),
        gh<_i18.BackendSession>(),
        gh<_i18.ClientDeviceTag>(),
        gh<_i222.AppRuntime>(),
      ),
    );
    gh.lazySingleton<_i18.ApiClient>(
      () => backendClientModule.apiClient(
        gh<_i18.BackendClientConfig>(),
        gh<_i18.BackendSession>(),
        gh<_i18.ClientDeviceTag>(),
      ),
    );
    gh.lazySingleton<_i525.SwitchToPostsRiverpod>(
      () => navigationPortsModule.switchToPostsRiverpod(
        gh<_i81.PostsRiverpodRoute>(),
      ),
    );
    gh.factory<_i62.StartAppBootstrapUseCase>(
      () => _i62.StartAppBootstrapUseCase(gh<_i816.AppBootstrapRepository>()),
    );
    gh.factory<_i995.WaitForAppBootstrapUseCase>(
      () =>
          _i995.WaitForAppBootstrapUseCase(gh<_i816.AppBootstrapRepository>()),
    );
    gh.lazySingleton<_i416.AuthRouterGate>(
      () => _i416.AuthRouterGate(
        gh<_i662.ObserveAuthSessionUseCase>(),
        gh<_i901.WaitForAppBootstrapUseCase>(),
        gh<_i637.DeepLinks>(),
        gh<_i95.SignInRoute>(),
        gh<_i232.SignUpRoute>(),
        gh<_i863.SignInRiverpodRoute>(),
        gh<_i867.LaunchRoute>(),
        gh<_i828.PostsRoute>(),
        gh<_i328.BadRoutePageRoute>(),
      ),
    );
    await _i902.SettingsPackageModule().init(gh);
    return this;
  }
}

class _$AppConfigModule extends _i43.AppConfigModule {}

class _$AppRuntimeModule extends _i1055.AppRuntimeModule {}

class _$BackendClientModule extends _i400.BackendClientModule {}

class _$StorageModule extends _i399.StorageModule {}

class _$NavigationPortsModule extends _i585.NavigationPortsModule {}

class _$LocalStoreModule extends _i42.LocalStoreModule {}
