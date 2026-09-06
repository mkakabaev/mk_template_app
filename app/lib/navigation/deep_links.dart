import 'dart:async';

import 'package:app_links/app_links.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/navigation/route_utils.dart';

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

  static bool isPublic(String location) {
    final path = Uri.parse(location).path;
    return path == '/sign-in' || path == '/sign-up';
  }
}

/// Listens for `mk-app://` links and opens the matching router location.
///
/// Incoming links are held until [markReady] (after launch bootstrap) so the
/// app still starts on `/launch`. A protected link received while signed out
/// is kept and opened from [consumePending] after sign-in.
@lazySingleton
class DeepLinks {
  final GetAuthSessionUseCase _getAuthSession;

  String? _pending;
  var _ready = false;
  StreamSubscription<Uri>? _subscription;

  DeepLinks(this._getAuthSession);

  void start() {
    _subscription ??= AppLinks().uriLinkStream.listen(_onUri);
  }

  /// Call once bootstrap has finished and the UI may leave `/launch`.
  void markReady() => _ready = true;

  /// Opens a held public link (`/sign-in`, `/sign-up`). Leaves protected links pending.
  bool consumePendingIfPublic() {
    final location = _pending;
    if (location == null || !AppDeepLink.isPublic(location)) {
      return false;
    }
    _pending = null;
    MyGoRouter.instance.go(location);
    return true;
  }

  /// Opens a held link after a successful sign-in (or any "go home" navigation).
  bool consumePending() {
    final location = _pending;
    if (location == null) {
      return false;
    }
    _pending = null;
    MyGoRouter.instance.go(location);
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
    if (session.isSignedIn || AppDeepLink.isPublic(location)) {
      _pending = null;
      MyGoRouter.instance.go(location);
      return;
    }

    if (!session.isEstablishing) {
      MyGoRouter.instance.go('/sign-in');
    }
  }
}
