import 'dart:async';

import 'package:app_links/app_links.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';

import 'my_go_router.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';

/// Custom URL scheme. Links look like `mk-app://posts/12/comments`.
abstract final class AppDeepLink {
  static const scheme = 'mk-app';

  /// Maps `mk-app://{router-path}` onto a GoRouter location.
  ///
  /// Custom-scheme URIs put the first path segment in [Uri.host]:
  /// `mk-app://posts/12/comments` → host `posts`, path `/12/comments`.
  /// Triple-slash form `mk-app:///posts` is also accepted.
  static String? locationFrom(Uri uri) {
    if (uri.scheme != scheme) {
      return null;
    }

    final host = uri.host;
    final path = uri.path;
    var routePath = host.isEmpty
        ? (path.isEmpty ? '/' : (path.startsWith('/') ? path : '/$path'))
        : '/$host${(path.isEmpty || path == '/') ? '' : path}';

    if (routePath.length > 1 && routePath.endsWith('/')) {
      routePath = routePath.substring(0, routePath.length - 1);
    }

    return uri.hasQuery ? '$routePath?${uri.query}' : routePath;
  }

  /// Whether [location] targets one of the unauthenticated entry paths.
  static bool isPublic(String location, Set<String> publicPaths) {
    return publicPaths.contains(Uri.parse(location).path);
  }
}

/// Listens for `mk-app://` links and opens the matching router location.
///
/// Incoming links are held until [markReady] (after launch bootstrap) so the
/// app still starts on `/launch`. A protected link received while signed out
/// is kept and opened from [consumePending] / [AuthRouterGate] after sign-in.
/// Auth destinations themselves are owned by [AuthRouterGate], not this class.
@lazySingleton
class DeepLinks {
  final GetAuthSessionUseCase _getAuthSession;
  final SignInRoute _signIn;
  final SignUpRoute _signUp;

  String? _pending;
  var _ready = false;
  StreamSubscription<Uri>? _subscription;

  DeepLinks(this._getAuthSession, this._signIn, this._signUp);

  Set<String> get _publicPaths => {_signIn.path, _signUp.path};

  /// Held deep-link location, if any (does not clear).
  String? get pending => _pending;

  void start() {
    _subscription ??= AppLinks().uriLinkStream.listen(_onUri);
  }

  /// Call once bootstrap has finished and the UI may leave `/launch`.
  void markReady() => _ready = true;

  /// Returns and clears the held location without navigating.
  String? takePending() {
    final location = _pending;
    _pending = null;
    return location;
  }

  /// Opens a held public link (`SignInRoute`, `SignUpRoute`). Leaves protected links pending.
//   bool consumePendingIfPublic() {
//     final location = _pending;
//     if (location == null || !AppDeepLink.isPublic(location, _publicPaths)) {
//       return false;
//     }
//     _pending = null;
//     _openLocation(location);
//     return true;
//   }

  /// Opens a held link after a successful sign-in (or any "go home" navigation).
  bool consumePending() {
    final location = takePending();
    if (location == null) {
      return false;
    }
    _openLocation(location);
    return true;
  }

  Future<void> _onUri(Uri uri) async {
    final location = AppDeepLink.locationFrom(uri);
    if (location == null) {
      return;
    }
    _pending = location;
    if (!_ready) {
      return;
    }
    await _openPending();
  }

  Future<void> _openPending() async {
    final location = _pending;
    if (location == null) {
      return;
    }

    final session = await _getAuthSession().first;
    if (session.isSignedIn || AppDeepLink.isPublic(location, _publicPaths)) {
      _pending = null;
      _openLocation(location);
      return;
    }

    // Protected link while signed out: keep pending for after sign-in.
    // Navigate to the protected location so the top-level auth redirect
    // sends the user to sign-in without clearing [_pending].
    if (!session.isEstablishing) {
      MyGoRouter.instance.go(location);
    }
  }

  /// Prefer typed route ports for known screens; fall back to location for arbitrary deep links.
  void _openLocation(String location) {
    final path = Uri.parse(location).path;
    if (path == _signIn.path) {
      _signIn.go();
      return;
    }
    if (path == _signUp.path) {
      _signUp.go();
      return;
    }
    MyGoRouter.instance.go(location);
  }
}
