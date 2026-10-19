import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:go_router/go_router.dart';

import 'package:app/di/di.dart';
import 'package:app/features/app/app.dart';
import 'package:app/features/auth/auth.dart';

import 'deep_links.dart';
import 'routes/bad_route_page.dart';
import 'routes/launch.dart';
import 'routes/posts.dart';
import 'routes/sign_in+riverpod.dart';
import 'routes/sign_in.dart';
import 'routes/sign_up.dart';

/// Single auth gate for GoRouter: top-level [redirect] + [ChangeNotifier] for [GoRouter.refreshListenable].
@lazySingleton
class AuthRouterGate extends ChangeNotifier {
  final ObserveAuthSessionUseCase _observeAuthSession;
  final WaitForAppBootstrapUseCase _waitForAppBootstrap;
  final DeepLinks _deepLinks;
  final SignInRoute _signIn;
  final SignUpRoute _signUp;
  final SignInRiverpodRoute _signInRiverpod;
  final LaunchRoute _launch;
  final PostsRoute _posts;
  final BadRoutePageRoute _badRoute;

  var _uiReady = false;
  var _session = const AuthSession.initial();
  StreamSubscription<AuthSession>? _subscription;
  Future<void>? _completeLaunchFuture;

  AuthRouterGate(
    this._observeAuthSession,
    this._waitForAppBootstrap,
    this._deepLinks,
    this._signIn,
    this._signUp,
    this._signInRiverpod,
    this._launch,
    this._posts,
    this._badRoute,
  ) {
    _subscription = _observeAuthSession().listen((session) {
      _session = session;
      notifyListeners();
    });
  }

  /// Single leave-splash API: waits for bootstrap established + [minSplash], then
  /// marks UI ready and releases held deep links. Safe to call more than once.
  Future<void> completeLaunch({Duration minSplash = const Duration(seconds: 2)}) {
    return _completeLaunchFuture ??= _completeLaunch(minSplash: minSplash);
  }

  Future<void> _completeLaunch({required Duration minSplash}) async {
    if (_uiReady) {
      return;
    }

    // Prefer [Future.value] for a zero splash so widget tests (fake async) do not hang.
    final splash = minSplash == Duration.zero ? Future<void>.value() : Future<void>.delayed(minSplash);
    await (_waitForAppBootstrap(), splash).wait;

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

  String? redirect(BuildContext _, GoRouterState state) {
    final publicPaths = {_signIn.path, _signUp.path, _signInRiverpod.path};
    final pending = _deepLinks.pending;

    final decision = resolveRedirect(
      uiReady: _uiReady,
      session: _session,
      matchedLocation: state.matchedLocation,
      pendingLocation: pending,
      publicPaths: publicPaths,
      launchPath: _launch.path,
      badRoutePath: _badRoute.path,
    );

    // Consume the hold only after we are allowed to stay on that screen.
    // Matching the pending URI is not enough: a signed-out user can land on
    // `/posts` via `mk-app://posts` and must still be sent to sign-in.
    if (shouldConsumePendingArrival(decision: decision, currentUri: state.uri, pendingLocation: pending)) {
      _deepLinks.clearPending();
    }

    switch (decision) {
      case AuthRedirectStay():
        return null;
      case AuthRedirectToSignIn():
        // Presentation comes from SignInRoute.presentation (fullscreenDialog).
        return _signIn.path;
      case AuthRedirectToPosts():
        // Presentation comes from the shell pageBuilder default (flip).
        return _posts.path;
      case AuthRedirectToPending(:final location):
        return location;
      case AuthRedirectToLaunch():
        return _launch.path;
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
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

/// Whether arriving at [pendingLocation] should drop the hold.
///
/// Only when the gate would let the user stay. A path match alone is not
/// success: signed-out + `/posts` still redirects to sign-in and must keep
/// the hold for after login.
@visibleForTesting
bool shouldConsumePendingArrival({
  required AuthRedirectDecision decision,
  required Uri currentUri,
  required String? pendingLocation,
}) {
  return pendingLocation != null &&
      AppDeepLink.locationsMatch(currentUri, pendingLocation) &&
      decision is AuthRedirectStay;
}
