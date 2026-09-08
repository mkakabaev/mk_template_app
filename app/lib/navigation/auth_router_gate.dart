import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';

import 'deep_links.dart';
import 'my_transition_page.dart';
import 'routes/bad_route_page_route.dart';
import 'routes/launch_route.dart';
import 'routes/posts_route.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';

/// Single auth gate for GoRouter: top-level [redirect] + [ChangeNotifier] for [GoRouter.refreshListenable].
@lazySingleton
class AuthRouterGate extends ChangeNotifier {
  final GetAuthSessionUseCase _getAuthSession;
  final DeepLinks _deepLinks;
  final SignInRoute _signIn;
  final SignUpRoute _signUp;
  final LaunchRoute _launch;
  final PostsRoute _posts;
  final BadRoutePageRoute _badRoute;

  var _uiReady = false;
  var _session = const AuthSession.initial();
  StreamSubscription<AuthSession>? _subscription;

  AuthRouterGate(
    this._getAuthSession,
    this._deepLinks,
    this._signIn,
    this._signUp,
    this._launch,
    this._posts,
    this._badRoute,
  ) {
    _subscription = _getAuthSession().listen((session) {
      _session = session;
      notifyListeners();
    });
  }

  /// Call once bootstrap has finished and the UI may leave `/launch`.
  void markReady() {
    if (_uiReady) {
      return;
    }
    _uiReady = true;
    _deepLinks.markReady();
    notifyListeners();
  }

  @visibleForTesting
  bool get uiReady => _uiReady;

  @visibleForTesting
  AuthSession get session => _session;

  String? redirect(BuildContext context, GoRouterState state) {
    final publicPaths = {_signIn.path, _signUp.path};

    final decision = resolveRedirect(
      uiReady: _uiReady,
      session: _session,
      matchedLocation: state.matchedLocation,
      pendingLocation: _deepLinks.pending,
      publicPaths: publicPaths,
      launchPath: _launch.path,
      badRoutePath: _badRoute.path,
    );

    switch (decision) {
      case AuthRedirectStay():
        return null;
      case AuthRedirectToSignIn():
        MyTransitionPage.prepareContext(fullscreenDialog: true);
        return _signIn.path;
      case AuthRedirectToPosts():
        MyTransitionPage.prepareContext(transition: MyRouteTransition.flip);
        return _posts.path;
      case AuthRedirectToPending(:final location):
        _deepLinks.takePending();
        return location;
      case AuthRedirectToLaunch():
        return _launch.path;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Pure redirect decision for tests and [AuthRouterGate.redirect].
@visibleForTesting
sealed class AuthRedirectDecision {
  const AuthRedirectDecision();
}

/// Keep the current matched location (GoRouter redirect returns `null`).
@visibleForTesting
final class AuthRedirectStay extends AuthRedirectDecision {
  const AuthRedirectStay();
}

/// Send the user to sign-in (typically when signed out on a protected route).
@visibleForTesting
final class AuthRedirectToSignIn extends AuthRedirectDecision {
  const AuthRedirectToSignIn();
}

/// Send a signed-in user off an auth-entry route to the default home tab.
@visibleForTesting
final class AuthRedirectToPosts extends AuthRedirectDecision {
  const AuthRedirectToPosts();
}

/// Force `/launch` while the UI is not ready yet (defensive).
@visibleForTesting
final class AuthRedirectToLaunch extends AuthRedirectDecision {
  const AuthRedirectToLaunch();
}

/// Open a held deep-link location instead of the default home / sign-in target.
@visibleForTesting
final class AuthRedirectToPending extends AuthRedirectDecision {
  final String location;
  const AuthRedirectToPending(this.location);
}

/// Resolves where auth gating should send the user. Side-effect free.
@visibleForTesting
AuthRedirectDecision resolveRedirect({
  required bool uiReady,
  required AuthSession session,
  required String matchedLocation,
  required String? pendingLocation,
  required Set<String> publicPaths,
  required String launchPath,
  required String badRoutePath,
}) {
  final path = Uri.tryParse(matchedLocation)?.path ?? matchedLocation;

  if (!uiReady) {
    if (path == launchPath) {
      return const AuthRedirectStay();
    }
    return const AuthRedirectToLaunch();
  }

  if (session is AuthSessionInitial || session.isEstablishing) {
    return const AuthRedirectStay();
  }

  if (session.isSignedIn) {
    final isAuthEntry = path == launchPath || publicPaths.contains(path);
    if (!isAuthEntry) {
      return const AuthRedirectStay();
    }
    if (pendingLocation != null) {
      return AuthRedirectToPending(pendingLocation);
    }
    return const AuthRedirectToPosts();
  }

  if (path == badRoutePath || publicPaths.contains(path)) {
    return const AuthRedirectStay();
  }

  if (pendingLocation != null && AppDeepLink.isPublic(pendingLocation, publicPaths)) {
    return AuthRedirectToPending(pendingLocation);
  }

  return const AuthRedirectToSignIn();
}
