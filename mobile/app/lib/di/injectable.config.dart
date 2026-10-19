// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:app/app_config.dart' as _i433;
import 'package:app/app_runtime.dart' as _i133;
import 'package:app/features/app/app.dart' as _i901;
import 'package:app/features/app/data/repositories/app_bootstrap_repository+impl.dart'
    as _i519;
import 'package:app/features/app/domain/repositories/app_bootstrap_repository.dart'
    as _i816;
import 'package:app/features/app/domain/use_cases/start_app_bootstrap.dart'
    as _i62;
import 'package:app/features/app/domain/use_cases/wait_for_app_bootstrap.dart'
    as _i995;
import 'package:app/features/auth/auth.dart' as _i489;
import 'package:app/features/auth/data/repositories/auth_repository+impl.dart'
    as _i159;
import 'package:app/features/auth/domain/repositories/auth_repository.dart'
    as _i765;
import 'package:app/features/auth/domain/use_cases/get_credentials_hint.dart'
    as _i989;
import 'package:app/features/auth/domain/use_cases/initialize_auth_session.dart'
    as _i487;
import 'package:app/features/auth/domain/use_cases/observe_auth_session.dart'
    as _i810;
import 'package:app/features/auth/domain/use_cases/sign_in.dart' as _i729;
import 'package:app/features/auth/domain/use_cases/sign_out.dart' as _i405;
import 'package:app/features/auth/domain/use_cases/sign_up.dart' as _i646;
import 'package:app/features/comments/data/repositories/comments_repository+impl.dart'
    as _i1021;
import 'package:app/features/comments/domain/repositories/comments_repository.dart'
    as _i240;
import 'package:app/features/comments/domain/use_cases/observe_comments_for_post.dart'
    as _i417;
import 'package:app/features/comments/domain/use_cases/reload_comments_for_post.dart'
    as _i672;
import 'package:app/features/comments/domain/use_cases/subscribe_to_post_comment_likes.dart'
    as _i794;
import 'package:app/features/comments/domain/use_cases/toggle_comment_like.dart'
    as _i389;
import 'package:app/features/comments/domain/use_cases/unsubscribe_from_post_comment_likes.dart'
    as _i707;
import 'package:app/features/posts/data/repositories/posts_repository+impl.dart'
    as _i466;
import 'package:app/features/posts/domain/repositories/posts_repository.dart'
    as _i830;
import 'package:app/features/posts/domain/use_cases/observe_posts_for_user.dart'
    as _i546;
import 'package:app/features/posts/domain/use_cases/reload_posts_for_user.dart'
    as _i1;
import 'package:app/features/posts/domain/use_cases/subscribe_to_user_post_likes.dart'
    as _i68;
import 'package:app/features/posts/domain/use_cases/toggle_post_like.dart'
    as _i16;
import 'package:app/features/posts/domain/use_cases/unsubscribe_from_user_post_likes.dart'
    as _i818;
import 'package:app/features/reachability/data/repositories/reachability_repository+impl.dart'
    as _i44;
import 'package:app/features/reachability/domain/repositories/reachability_repository.dart'
    as _i1022;
import 'package:app/features/reachability/domain/use_cases/observe_reachability.dart'
    as _i423;
import 'package:app/features/reachability/domain/use_cases/wait_for_reachability.dart'
    as _i661;
import 'package:app/features/reachability/reachability.dart' as _i843;
import 'package:app/features/settings/data/repositories/settings_repository+impl.dart'
    as _i616;
import 'package:app/features/settings/domain/repositories/settings_repository.dart'
    as _i437;
import 'package:app/features/settings/domain/use_cases/initialize_settings.dart'
    as _i748;
import 'package:app/features/settings/domain/use_cases/observe_settings.dart'
    as _i983;
import 'package:app/features/settings/domain/use_cases/set_device_tag.dart'
    as _i1069;
import 'package:app/features/settings/domain/use_cases/set_theme_mode.dart'
    as _i673;
import 'package:app/features/users/data/repositories/users_repository+impl.dart'
    as _i415;
import 'package:app/features/users/domain/repositories/users_repository.dart'
    as _i83;
import 'package:app/features/users/domain/use_cases/get_my_user.dart' as _i984;
import 'package:app/features/users/domain/use_cases/observe_my_user.dart'
    as _i518;
import 'package:app/features/users/domain/use_cases/observe_user.dart' as _i831;
import 'package:app/features/users/domain/use_cases/observe_users.dart'
    as _i727;
import 'package:app/features/users/domain/use_cases/reload_my_user.dart'
    as _i910;
import 'package:app/features/users/domain/use_cases/reload_users.dart' as _i332;
import 'package:app/features/users/users.dart' as _i568;
import 'package:app/navigation/auth_router_gate.dart' as _i416;
import 'package:app/navigation/deep_link_source.dart' as _i824;
import 'package:app/navigation/deep_links.dart' as _i637;
import 'package:app/navigation/routes/bad_route_page.dart' as _i328;
import 'package:app/navigation/routes/home.dart' as _i344;
import 'package:app/navigation/routes/launch.dart' as _i867;
import 'package:app/navigation/routes/post_comments+riverpod.dart' as _i0;
import 'package:app/navigation/routes/post_comments.dart' as _i945;
import 'package:app/navigation/routes/posts+riverpod.dart' as _i1027;
import 'package:app/navigation/routes/posts.dart' as _i828;
import 'package:app/navigation/routes/settings+riverpod.dart' as _i500;
import 'package:app/navigation/routes/settings.dart' as _i829;
import 'package:app/navigation/routes/sign_in+riverpod.dart' as _i517;
import 'package:app/navigation/routes/sign_in.dart' as _i95;
import 'package:app/navigation/routes/sign_up.dart' as _i232;
import 'package:app/navigation/routes/user_posts.dart' as _i868;
import 'package:app/navigation/routes/user_profile.dart' as _i528;
import 'package:app/navigation/routes/users.dart' as _i691;
import 'package:app/services/backend_client/api_client/api_client.dart'
    as _i1005;
import 'package:app/services/backend_client/api_client/api_client_module.dart'
    as _i969;
import 'package:app/services/backend_client/backend_session.dart' as _i812;
import 'package:app/services/backend_client/client_device_tag.dart' as _i115;
import 'package:app/services/backend_client/realtime/realtime_client.dart'
    as _i215;
import 'package:app/services/backend_client/realtime/realtime_client_module.dart'
    as _i289;
import 'package:app/services/image_service/image_service+impl.dart' as _i41;
import 'package:app/services/image_service/image_service.dart' as _i666;
import 'package:app/services/local_store/local_store.dart' as _i978;
import 'package:app/services/local_store/local_store_module.dart' as _i454;
import 'package:app/services/preferences_storage/preferences_storage.dart'
    as _i158;
import 'package:app/services/reachability/reachability_service+impl.dart'
    as _i410;
import 'package:app/services/reachability/reachability_service.dart' as _i959;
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
    final appConfigModule = _$AppConfigModule();
    final localStoreModule = _$LocalStoreModule();
    final apiClientModule = _$ApiClientModule();
    final realtimeClientModule = _$RealtimeClientModule();
    gh.lazySingleton<_i433.AppConfig>(() => appConfigModule.appConfig());
    gh.lazySingleton<_i133.AppRuntime>(() => _i133.AppRuntime());
    gh.lazySingleton<_i328.BadRoutePageRoute>(() => _i328.BadRoutePageRoute());
    gh.lazySingleton<_i344.HomeRoute>(() => _i344.HomeRoute());
    gh.lazySingleton<_i867.LaunchRoute>(() => _i867.LaunchRoute());
    gh.lazySingleton<_i0.PostCommentsRiverpodRoute>(
      () => _i0.PostCommentsRiverpodRoute(),
    );
    gh.lazySingleton<_i945.PostCommentsRoute>(() => _i945.PostCommentsRoute());
    gh.lazySingleton<_i500.SettingsRiverpodRoute>(
      () => _i500.SettingsRiverpodRoute(),
    );
    gh.lazySingleton<_i829.SettingsRoute>(() => _i829.SettingsRoute());
    gh.lazySingleton<_i517.SignInRiverpodRoute>(
      () => _i517.SignInRiverpodRoute(),
    );
    gh.lazySingleton<_i95.SignInRoute>(() => _i95.SignInRoute());
    gh.lazySingleton<_i232.SignUpRoute>(() => _i232.SignUpRoute());
    gh.lazySingleton<_i868.UserPostsRoute>(() => _i868.UserPostsRoute());
    gh.lazySingleton<_i528.UserProfileRoute>(() => _i528.UserProfileRoute());
    gh.lazySingleton<_i812.BackendSession>(() => _i812.BackendSession());
    gh.lazySingleton<_i115.ClientDeviceTag>(() => _i115.ClientDeviceTag());
    gh.lazySingleton<_i158.PreferencesStorage>(
      () => _i158.PreferencesStorage(),
    );
    gh.lazySingleton<_i339.SecureStorage>(() => _i339.SecureStorage());
    gh.lazySingleton<_i666.ImageService>(() => _i41.ImageServiceImpl());
    gh.lazySingleton<_i824.DeepLinkSource>(
      () => _i824.AppLinksDeepLinkSource(),
    );
    gh.lazySingleton<_i691.UsersRoute>(
      () => _i691.UsersRoute(gh<_i868.UserPostsRoute>()),
    );
    gh.lazySingleton<_i1027.PostsRiverpodRoute>(
      () => _i1027.PostsRiverpodRoute(gh<_i0.PostCommentsRiverpodRoute>()),
    );
    gh.lazySingleton<_i959.ReachabilityService>(
      () => _i410.ReachabilityServiceImpl(),
    );
    gh.lazySingleton<_i828.PostsRoute>(
      () => _i828.PostsRoute(gh<_i945.PostCommentsRoute>()),
    );
    gh.lazySingleton<_i978.LocalStore>(
      () => localStoreModule.localStore(
        gh<_i433.AppConfig>(),
        gh<_i133.AppRuntime>(),
      ),
    );
    gh.lazySingleton<_i437.SettingsRepository>(
      () => _i616.SettingsRepositoryImpl(
        gh<_i158.PreferencesStorage>(),
        gh<_i115.ClientDeviceTag>(),
      ),
    );
    gh.lazySingleton<_i1022.ReachabilityRepository>(
      () => _i44.ReachabilityRepositoryImpl(gh<_i959.ReachabilityService>()),
    );
    gh.lazySingleton<_i1005.ApiClient>(
      () => apiClientModule.apiClient(
        gh<_i433.AppConfig>(),
        gh<_i812.BackendSession>(),
        gh<_i115.ClientDeviceTag>(),
      ),
    );
    gh.lazySingleton<_i215.RealtimeClient>(
      () => realtimeClientModule.realtimeClient(
        gh<_i433.AppConfig>(),
        gh<_i812.BackendSession>(),
        gh<_i115.ClientDeviceTag>(),
      ),
    );
    gh.lazySingleton<_i765.AuthRepository>(
      () => _i159.AuthRepositoryImpl(
        gh<_i1005.ApiClient>(),
        gh<_i812.BackendSession>(),
        gh<_i339.SecureStorage>(),
      ),
    );
    gh.factory<_i423.ObserveReachabilityUseCase>(
      () =>
          _i423.ObserveReachabilityUseCase(gh<_i1022.ReachabilityRepository>()),
    );
    gh.factory<_i661.WaitForReachabilityUseCase>(
      () =>
          _i661.WaitForReachabilityUseCase(gh<_i1022.ReachabilityRepository>()),
    );
    gh.factory<_i989.GetCredentialsHintUseCase>(
      () => _i989.GetCredentialsHintUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i487.InitializeAuthSessionUseCase>(
      () => _i487.InitializeAuthSessionUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i810.ObserveAuthSessionUseCase>(
      () => _i810.ObserveAuthSessionUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i729.SignInUseCase>(
      () => _i729.SignInUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i405.SignOutUseCase>(
      () => _i405.SignOutUseCase(gh<_i765.AuthRepository>()),
    );
    gh.factory<_i646.SignUpUseCase>(
      () => _i646.SignUpUseCase(gh<_i765.AuthRepository>()),
    );
    gh.lazySingleton<_i83.UsersRepository>(
      () => _i415.UsersRepositoryImpl(
        gh<_i1005.ApiClient>(),
        gh<_i978.LocalStore>(),
        gh<_i489.ObserveAuthSessionUseCase>(),
      ),
    );
    gh.factory<_i748.InitializeSettingsUseCase>(
      () => _i748.InitializeSettingsUseCase(gh<_i437.SettingsRepository>()),
    );
    gh.factory<_i983.ObserveSettingsUseCase>(
      () => _i983.ObserveSettingsUseCase(gh<_i437.SettingsRepository>()),
    );
    gh.factory<_i1069.SetDeviceTagUseCase>(
      () => _i1069.SetDeviceTagUseCase(gh<_i437.SettingsRepository>()),
    );
    gh.factory<_i673.SetThemeModeUseCase>(
      () => _i673.SetThemeModeUseCase(gh<_i437.SettingsRepository>()),
    );
    gh.factory<_i984.GetMyUserUseCase>(
      () => _i984.GetMyUserUseCase(gh<_i83.UsersRepository>()),
    );
    gh.factory<_i518.ObserveMyUserUseCase>(
      () => _i518.ObserveMyUserUseCase(gh<_i83.UsersRepository>()),
    );
    gh.factory<_i831.ObserveUserUseCase>(
      () => _i831.ObserveUserUseCase(gh<_i83.UsersRepository>()),
    );
    gh.factory<_i727.ObserveUsersUseCase>(
      () => _i727.ObserveUsersUseCase(gh<_i83.UsersRepository>()),
    );
    gh.factory<_i910.ReloadMyUserUseCase>(
      () => _i910.ReloadMyUserUseCase(gh<_i83.UsersRepository>()),
    );
    gh.factory<_i332.ReloadUsersUseCase>(
      () => _i332.ReloadUsersUseCase(gh<_i83.UsersRepository>()),
    );
    gh.lazySingleton<_i637.DeepLinks>(
      () => _i637.DeepLinks(
        gh<_i489.ObserveAuthSessionUseCase>(),
        gh<_i95.SignInRoute>(),
        gh<_i232.SignUpRoute>(),
        gh<_i824.DeepLinkSource>(),
      ),
    );
    gh.lazySingleton<_i830.PostsRepository>(
      () => _i466.PostsRepositoryImpl(
        gh<_i1005.ApiClient>(),
        gh<_i978.LocalStore>(),
        gh<_i215.RealtimeClient>(),
        gh<_i568.ObserveMyUserUseCase>(),
      ),
    );
    gh.lazySingleton<_i816.AppBootstrapRepository>(
      () => _i519.AppBootstrapRepositoryImpl(
        gh<_i489.InitializeAuthSessionUseCase>(),
        gh<_i568.ReloadMyUserUseCase>(),
        gh<_i843.WaitForReachabilityUseCase>(),
      ),
    );
    gh.lazySingleton<_i240.CommentsRepository>(
      () => _i1021.CommentsRepositoryImpl(
        gh<_i1005.ApiClient>(),
        gh<_i978.LocalStore>(),
        gh<_i215.RealtimeClient>(),
        gh<_i568.ObserveMyUserUseCase>(),
      ),
    );
    gh.factory<_i546.ObservePostsForUserUseCase>(
      () => _i546.ObservePostsForUserUseCase(gh<_i830.PostsRepository>()),
    );
    gh.factory<_i1.ReloadPostsForUserUseCase>(
      () => _i1.ReloadPostsForUserUseCase(gh<_i830.PostsRepository>()),
    );
    gh.factory<_i68.SubscribeToUserPostLikesUseCase>(
      () => _i68.SubscribeToUserPostLikesUseCase(gh<_i830.PostsRepository>()),
    );
    gh.factory<_i16.TogglePostLikeUseCase>(
      () => _i16.TogglePostLikeUseCase(gh<_i830.PostsRepository>()),
    );
    gh.factory<_i818.UnsubscribeFromUserPostLikesUseCase>(
      () => _i818.UnsubscribeFromUserPostLikesUseCase(
        gh<_i830.PostsRepository>(),
      ),
    );
    gh.factory<_i62.StartAppBootstrapUseCase>(
      () => _i62.StartAppBootstrapUseCase(gh<_i816.AppBootstrapRepository>()),
    );
    gh.factory<_i995.WaitForAppBootstrapUseCase>(
      () =>
          _i995.WaitForAppBootstrapUseCase(gh<_i816.AppBootstrapRepository>()),
    );
    gh.factory<_i417.ObserveCommentsForPostUseCase>(
      () => _i417.ObserveCommentsForPostUseCase(gh<_i240.CommentsRepository>()),
    );
    gh.factory<_i672.ReloadCommentsForPostUseCase>(
      () => _i672.ReloadCommentsForPostUseCase(gh<_i240.CommentsRepository>()),
    );
    gh.factory<_i794.SubscribeToPostCommentLikesUseCase>(
      () => _i794.SubscribeToPostCommentLikesUseCase(
        gh<_i240.CommentsRepository>(),
      ),
    );
    gh.factory<_i389.ToggleCommentLikeUseCase>(
      () => _i389.ToggleCommentLikeUseCase(gh<_i240.CommentsRepository>()),
    );
    gh.factory<_i707.UnsubscribeFromPostCommentLikesUseCase>(
      () => _i707.UnsubscribeFromPostCommentLikesUseCase(
        gh<_i240.CommentsRepository>(),
      ),
    );
    gh.lazySingleton<_i416.AuthRouterGate>(
      () => _i416.AuthRouterGate(
        gh<_i489.ObserveAuthSessionUseCase>(),
        gh<_i901.WaitForAppBootstrapUseCase>(),
        gh<_i637.DeepLinks>(),
        gh<_i95.SignInRoute>(),
        gh<_i232.SignUpRoute>(),
        gh<_i517.SignInRiverpodRoute>(),
        gh<_i867.LaunchRoute>(),
        gh<_i828.PostsRoute>(),
        gh<_i328.BadRoutePageRoute>(),
      ),
    );
    return this;
  }
}

class _$AppConfigModule extends _i433.AppConfigModule {}

class _$LocalStoreModule extends _i454.LocalStoreModule {}

class _$ApiClientModule extends _i969.ApiClientModule {}

class _$RealtimeClientModule extends _i289.RealtimeClientModule {}
