import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/app.dart';
import 'package:app/app_config.dart';
import 'package:app/di/di.dart';
import 'package:app/features/app/domain/use_cases/wait_for_app_bootstrap.dart';
import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/auth/domain/use_cases/observe_auth_session.dart';
import 'package:app/features/auth/domain/use_cases/get_credentials_hint.dart';
import 'package:app/features/auth/domain/use_cases/sign_in.dart';
import 'package:app/features/auth/domain/use_cases/sign_out.dart';
import 'package:app/features/auth/domain/use_cases/sign_up.dart';
import 'package:app/features/comments/domain/use_cases/observe_comments_for_post.dart';
import 'package:app/features/comments/domain/use_cases/reload_comments_for_post.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/observe_posts_for_user.dart';
import 'package:app/features/posts/domain/use_cases/reload_posts_for_user.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/features/users/domain/entities/user.dart';
import 'package:app/features/users/domain/entities/users.dart';
import 'package:app/features/users/domain/entities/user_id.dart';
import 'package:app/features/users/domain/use_cases/get_my_user.dart';
import 'package:app/features/users/domain/use_cases/observe_my_user.dart';
import 'package:app/features/users/domain/use_cases/observe_user.dart';
import 'package:app/features/users/domain/use_cases/observe_users.dart';
import 'package:app/features/users/domain/use_cases/reload_my_user.dart';
import 'package:app/features/users/domain/use_cases/reload_users.dart';
import 'package:app/navigation/auth_router_gate.dart';
import 'package:app/navigation/deep_link_source.dart';
import 'package:app/navigation/deep_links.dart';
import 'package:app/navigation/my_go_router.dart';
import 'package:app/navigation/routes/bad_route_page.dart';
import 'package:app/navigation/routes/home.dart';
import 'package:app/navigation/routes/launch.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/navigation/routes/post_comments.dart';
import 'package:app/navigation/routes/posts+riverpod.dart';
import 'package:app/navigation/routes/posts.dart';
import 'package:app/navigation/routes/settings+riverpod.dart';
import 'package:app/navigation/routes/settings.dart';
import 'package:app/navigation/routes/sign_in+riverpod.dart';
import 'package:app/navigation/routes/sign_in.dart';
import 'package:app/navigation/routes/sign_up.dart';
import 'package:app/navigation/routes/user_profile.dart';
import 'package:app/navigation/routes/user_posts.dart';
import 'package:app/navigation/routes/users.dart';
import 'package:core/core.dart';

import 'fakes/auth_fakes.dart';
import 'fakes/comments_fakes.dart';
import 'fakes/deep_link_fakes.dart';
import 'fakes/posts_fakes.dart';
import 'fakes/settings_fakes.dart';
import 'fakes/users_fakes.dart';
import 'test_app_config.dart';
import 'test_get_it.dart';

/// Sample data so Posts / User Profile (indexed stack) never sit on a spinner.
Posts samplePosts() =>
    Posts(
      items: [
        Post(
          id: PostId.fromWire('1'),
          userId: UserId.fromWire('1'),
          title: 'Sample post',
          body: 'Body',
          tags: const [],
          commentsCount: 0,
        ),
      ],
    );

User sampleUser() => User(id: UserId.fromWire('1'), username: 'ada', firstName: 'Ada', lastName: 'Lovelace');

/// Handles returned by [registerAppTestDependencies] for injecting links / session.
class AppTestHarness {
  final DeepLinks deepLinks;
  final DeepLinkSource deepLinkSource;
  final BehaviorSubject<AuthSession> authSession;
  final BehaviorSubject<AppSettings> settings;

  /// Non-null when [deepLinkSource] is a [FakeDeepLinkSource].
  FakeDeepLinkSource? get fakeDeepLinkSource =>
      deepLinkSource is FakeDeepLinkSource ? deepLinkSource as FakeDeepLinkSource : null;

  const AppTestHarness({
    required this.deepLinks,
    required this.deepLinkSource,
    required this.authSession,
    required this.settings,
  });
}

/// Registers the real router graph + page use-case fakes, then finishes launch
/// with a zero splash so [MyApp] can redirect immediately.
///
/// By default uses [FakeDeepLinkSource] and does **not** call [DeepLinks.start]
/// (callers that need warm links should `await harness.deepLinks.start()`).
/// Pass a real [AppLinksDeepLinkSource] and [startDeepLinks]: true for device tests.
Future<AppTestHarness> registerAppTestDependencies({
  AuthSession session = const AuthSession.signedOut(),
  Posts? posts,
  User? user,
  AppThemeMode themeMode = AppThemeMode.system,
  DeepLinkSource? deepLinkSource,
  bool startDeepLinks = false,
}) async {
  await resetTestGetIt();
  MyGoRouter.debugReset();

  final loadedPosts = ValueState.loaded(posts ?? samplePosts());
  final loadedUser = ValueState.loaded(user ?? sampleUser());

  final authSession = BehaviorSubject<AuthSession>.seeded(session, sync: true);
  final settingsState = BehaviorSubject<AppSettings>.seeded(AppSettings(themeMode: themeMode), sync: true);
  final postsState = BehaviorSubject<ValueState<Posts>>.seeded(loadedPosts, sync: true);
  final userState = BehaviorSubject<ValueState<User>>.seeded(loadedUser, sync: true);
  final observedUser = BehaviorSubject<ValueState<User>>.seeded(const ValueState.empty(), sync: true);
  final usersState = BehaviorSubject<ValueState<Users>>.seeded(const ValueState.loaded(Users(items: [])), sync: true);

  final signInRoute = SignInRoute();
  final signInRiverpodRoute = SignInRiverpodRoute();
  final signUpRoute = SignUpRoute();
  final launchRoute = LaunchRoute();
  final commentsRoute = PostCommentsRoute();
  final commentsRiverpodRoute = PostCommentsRiverpodRoute();
  final postsRoute = PostsRoute(commentsRoute);
  final postsRiverpodRoute = PostsRiverpodRoute(commentsRiverpodRoute);
  final badRoute = BadRoutePageRoute();
  final homeRoute = HomeRoute();
  final userProfileRoute = UserProfileRoute();
  final userPostsRoute = UserPostsRoute();
  final usersRoute = UsersRoute(userPostsRoute);
  final settingsRoute = SettingsRoute();
  final settingsRiverpodRoute = SettingsRiverpodRoute();

  final source = deepLinkSource ?? FakeDeepLinkSource();
  final observeAuthSession = FakeObserveAuthSessionUseCase(authSession);
  final waitForBootstrap = FakeWaitForAppBootstrapUseCase();
  final deepLinks = DeepLinks(observeAuthSession, signInRoute, signUpRoute, source);
  final authGate = AuthRouterGate(
    observeAuthSession,
    waitForBootstrap,
    deepLinks,
    signInRoute,
    signUpRoute,
    signInRiverpodRoute,
    launchRoute,
    postsRoute,
    badRoute,
  );

  getIt
    ..registerSingleton<AppConfig>(testAppConfig)
    ..registerSingleton<ObserveAuthSessionUseCase>(observeAuthSession)
    ..registerSingleton<WaitForAppBootstrapUseCase>(waitForBootstrap)
    ..registerSingleton<DeepLinkSource>(source)
    ..registerSingleton<DeepLinks>(deepLinks, dispose: (links) => links.dispose())
    ..registerSingleton<SignInRoute>(signInRoute)
    ..registerSingleton<SignInRiverpodRoute>(signInRiverpodRoute)
    ..registerSingleton<SignUpRoute>(signUpRoute)
    ..registerSingleton<LaunchRoute>(launchRoute)
    ..registerSingleton<PostCommentsRoute>(commentsRoute)
    ..registerSingleton<PostCommentsRiverpodRoute>(commentsRiverpodRoute)
    ..registerSingleton<PostsRoute>(postsRoute)
    ..registerSingleton<PostsRiverpodRoute>(postsRiverpodRoute)
    ..registerSingleton<BadRoutePageRoute>(badRoute)
    ..registerSingleton<HomeRoute>(homeRoute)
    ..registerSingleton<UserProfileRoute>(userProfileRoute)
    ..registerSingleton<UserPostsRoute>(userPostsRoute)
    ..registerSingleton<UsersRoute>(usersRoute)
    ..registerSingleton<SettingsRoute>(settingsRoute)
    ..registerSingleton<SettingsRiverpodRoute>(settingsRiverpodRoute)
    ..registerSingleton<AuthRouterGate>(authGate, dispose: (gate) => gate.dispose())
    ..registerSingleton<ObserveSettingsUseCase>(FakeObserveSettingsUseCase(settingsState))
    ..registerSingleton<SetThemeModeUseCase>(
      FakeSetThemeModeUseCase((mode) async => settingsState.add(settingsState.value.copyWith(themeMode: mode))),
    )
    ..registerSingleton<SetDeviceTagUseCase>(
      FakeSetDeviceTagUseCase((tag) async => settingsState.add(settingsState.value.copyWith(deviceTag: tag))),
    )
    ..registerSingleton<GetCredentialsHintUseCase>(FakeGetCredentialsHintUseCase.pending())
    ..registerSingleton<SignInUseCase>(FakeSignInUseCase(null, authSession))
    ..registerSingleton<SignUpUseCase>(FakeSignUpUseCase())
    ..registerSingleton<SignOutUseCase>(FakeSignOutUseCase())
    ..registerSingleton<ObserveCommentsForPostUseCase>(FakeObserveCommentsForPostUseCase())
    ..registerSingleton<ReloadCommentsForPostUseCase>(FakeReloadCommentsForPostUseCase())
    ..registerSingleton<ObservePostsForUserUseCase>(FakeObservePostsForUserUseCase(postsState));
  registerIdlePostLikeUseCases();
  registerIdleCommentLikeUseCases();
  getIt
    ..registerSingleton<ReloadPostsForUserUseCase>(FakeReloadPostsForUserUseCase(Future.value(loadedPosts)))
    ..registerSingleton<GetMyUserUseCase>(FakeGetMyUserUseCase(user ?? sampleUser()))
    ..registerSingleton<ObserveMyUserUseCase>(FakeObserveMyUserUseCase(userState))
    ..registerSingleton<ObserveUserUseCase>(FakeObserveUserUseCase(observedUser))
    ..registerSingleton<ReloadMyUserUseCase>(FakeReloadMyUserUseCase(Future.value(loadedUser)))
    ..registerSingleton<ObserveUsersUseCase>(FakeObserveUsersUseCase(usersState))
    ..registerSingleton<ReloadUsersUseCase>(FakeReloadUsersUseCase(Future.value(usersState.value)));

  addTearDown(() async {
    await resetTestGetIt();
    await authSession.close();
    await settingsState.close();
    await postsState.close();
    await userState.close();
    await observedUser.close();
    await usersState.close();
    if (source is FakeDeepLinkSource) {
      await source.dispose();
    }
    MyGoRouter.debugReset();
  });

  if (startDeepLinks) {
    await deepLinks.start();
  }

  // Win the `??=` race before [LaunchPageBloc] so tests skip the 2s splash.
  await authGate.completeLaunch(minSplash: Duration.zero);

  return AppTestHarness(
    deepLinks: deepLinks,
    deepLinkSource: source,
    authSession: authSession,
    settings: settingsState,
  );
}

/// Pumps [MyApp] and advances past the 300ms route transition.
Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(ProviderScope(child: MyApp()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}
