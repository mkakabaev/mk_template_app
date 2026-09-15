import 'package:flutter_test/flutter_test.dart';

import 'package:app/app.dart';
import 'package:app/di/di.dart';
import 'package:app/features/app/domain/use_cases/wait_for_app_bootstrap.dart';
import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/auth/domain/use_cases/get_auth_session.dart';
import 'package:app/features/auth/domain/use_cases/get_credentials_hint.dart';
import 'package:app/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:app/features/auth/domain/use_cases/sign_out_use_case.dart';
import 'package:app/features/auth/domain/use_cases/sign_up_use_case.dart';
import 'package:app/features/comments/domain/use_cases/get_comments_for_post.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/get_my_posts.dart';
import 'package:app/features/posts/domain/use_cases/reload_my_posts.dart';
import 'package:app/features/users/domain/entities/user.dart';
import 'package:app/features/users/domain/entities/user_id.dart';
import 'package:app/features/users/domain/use_cases/get_my_user.dart';
import 'package:app/features/users/domain/use_cases/reload_my_user.dart';
import 'package:app/navigation/auth_router_gate.dart';
import 'package:app/navigation/deep_links.dart';
import 'package:app/navigation/my_go_router.dart';
import 'package:app/navigation/routes/bad_route_page_route.dart';
import 'package:app/navigation/routes/home_route.dart';
import 'package:app/navigation/routes/launch_route.dart';
import 'package:app/navigation/routes/post_comments_route.dart';
import 'package:app/navigation/routes/posts_route.dart';
import 'package:app/navigation/routes/sign_in_route.dart';
import 'package:app/navigation/routes/sign_up_route.dart';
import 'package:app/navigation/routes/user_profile_route.dart';
import 'package:core/core.dart';

import 'fakes/auth_fakes.dart';
import 'fakes/comments_fakes.dart';
import 'fakes/posts_fakes.dart';
import 'fakes/users_fakes.dart';
import 'test_get_it.dart';

/// Sample data so Posts / User Profile (indexed stack) never sit on a spinner.
Posts samplePosts() => Posts(
  items: [
    Post(id: 1, userId: UserId.fromWire(1), title: 'Sample post', body: 'Body', tags: const [], commentsCount: 0),
  ],
);

User sampleUser() => User(id: UserId.fromWire(1), username: 'ada', firstName: 'Ada', lastName: 'Lovelace');

/// Registers the real router graph + page use-case fakes, then finishes launch
/// with a zero splash so [MyApp] can redirect immediately.
///
/// Does not call [DeepLinks.start] (avoids the platform plugin). Call from a
/// widget test; cleanup is attached via [addTearDown].
Future<void> registerAppTestDependencies({
  AuthSession session = const AuthSession.signedOut(),
  Posts? posts,
  User? user,
}) async {
  await resetTestGetIt();
  MyGoRouter.debugReset();

  final loadedPosts = ValueState.loaded(posts ?? samplePosts());
  final loadedUser = ValueState.loaded(user ?? sampleUser());

  final authSession = BehaviorSubject<AuthSession>.seeded(session, sync: true);
  final postsState = BehaviorSubject<ValueState<Posts>>.seeded(loadedPosts, sync: true);
  final userState = BehaviorSubject<ValueState<User>>.seeded(loadedUser, sync: true);

  final signInRoute = SignInRoute();
  final signUpRoute = SignUpRoute();
  final launchRoute = LaunchRoute();
  final commentsRoute = PostCommentsRoute();
  final postsRoute = PostsRoute(commentsRoute);
  final badRoute = BadRoutePageRoute();
  final homeRoute = HomeRoute();
  final userProfileRoute = UserProfileRoute();

  final getAuthSession = FakeGetAuthSessionUseCase(authSession);
  final waitForBootstrap = FakeWaitForAppBootstrapUseCase();
  final deepLinks = DeepLinks(getAuthSession, signInRoute, signUpRoute);
  final authGate = AuthRouterGate(
    getAuthSession,
    waitForBootstrap,
    deepLinks,
    signInRoute,
    signUpRoute,
    launchRoute,
    postsRoute,
    badRoute,
  );

  getIt
    ..registerSingleton<GetAuthSessionUseCase>(getAuthSession)
    ..registerSingleton<WaitForAppBootstrapUseCase>(waitForBootstrap)
    ..registerSingleton<DeepLinks>(deepLinks)
    ..registerSingleton<SignInRoute>(signInRoute)
    ..registerSingleton<SignUpRoute>(signUpRoute)
    ..registerSingleton<LaunchRoute>(launchRoute)
    ..registerSingleton<PostCommentsRoute>(commentsRoute)
    ..registerSingleton<PostsRoute>(postsRoute)
    ..registerSingleton<BadRoutePageRoute>(badRoute)
    ..registerSingleton<HomeRoute>(homeRoute)
    ..registerSingleton<UserProfileRoute>(userProfileRoute)
    ..registerSingleton<AuthRouterGate>(authGate, dispose: (gate) => gate.dispose())
    ..registerSingleton<GetCredentialsHintUseCase>(FakeGetCredentialsHintUseCase.pending())
    ..registerSingleton<SignInUseCase>(FakeSignInUseCase())
    ..registerSingleton<SignUpUseCase>(FakeSignUpUseCase())
    ..registerSingleton<SignOutUseCase>(FakeSignOutUseCase())
    ..registerSingleton<GetCommentsForPostUseCase>(FakeGetCommentsForPostUseCase())
    ..registerSingleton<GetMyPostsUseCase>(FakeGetMyPostsUseCase(postsState))
    ..registerSingleton<ReloadMyPostsUseCase>(FakeReloadMyPostsUseCase(Future.value(loadedPosts)))
    ..registerSingleton<GetMyUserUseCase>(FakeGetMyUserUseCase(userState))
    ..registerSingleton<ReloadMyUserUseCase>(FakeReloadMyUserUseCase(Future.value(loadedUser)));

  addTearDown(() async {
    await resetTestGetIt();
    await authSession.close();
    await postsState.close();
    await userState.close();
    MyGoRouter.debugReset();
  });

  // Win the `??=` race before [LaunchPageBloc] so tests skip the 2s splash.
  await authGate.completeLaunch(minSplash: Duration.zero);
}

/// Pumps [MyApp] and advances past the 300ms route transition.
Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}
