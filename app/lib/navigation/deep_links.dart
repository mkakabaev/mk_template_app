import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';

import 'my_go_router.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';

/// Custom URL scheme. Links look like `mk-app://posts/12/comments`.
abstract final class AppDeepLink {
  static const scheme = 'mk-app';

  /// How long a held deep link remains valid while waiting for sign-in / UI ready.
  static const pendingTtl = Duration(minutes: 5);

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

  /// Whether the current router URI has landed on [pendingLocation].
  ///
  /// Path must match. If [pendingLocation] has a query, the current URI's query
  /// must match too (GoRouter's [matchedLocation] often omits query — pass [Uri]).
  static bool locationsMatch(Uri current, String pendingLocation) {
    final pending = Uri.parse(pendingLocation);
    if (current.path != pending.path) {
      return false;
    }
    if (!pending.hasQuery) {
      return true;
    }
    return current.query == pending.query;
  }

  /// Returns [location] when still within [ttl] of [heldAt]; otherwise `null`.
  @visibleForTesting
  static String? pendingIfFresh({
    required String? location,
    required DateTime? heldAt,
    required DateTime now,
    Duration ttl = pendingTtl,
  }) {
    if (location == null || heldAt == null) {
      return null;
    }
    if (now.difference(heldAt) > ttl) {
      return null;
    }
    return location;
  }
}

/// Listens for `mk-app://` links and opens the matching router location.
///
/// Incoming links are held until [AuthRouterGate.completeLaunch] (via [markReady])
/// so the app still starts on `/launch`. A protected link received while signed
/// out is kept (with [AppDeepLink.pendingTtl]) and opened by [AuthRouterGate]
/// after sign-in. Auth destinations themselves are owned by the gate.
@lazySingleton
class DeepLinks {
  final GetAuthSessionUseCase _getAuthSession;
  final SignInRoute _signIn;
  final SignUpRoute _signUp;

  String? _pending;
  DateTime? _pendingAt;
  var _ready = false;
  StreamSubscription<Uri>? _subscription;

  DeepLinks(this._getAuthSession, this._signIn, this._signUp);

  Set<String> get _publicPaths => {_signIn.path, _signUp.path};

  /// Held deep-link location if still within TTL (does not clear when fresh).
  /// Expired holds are cleared and return `null`.
  String? get pending {
    final fresh = AppDeepLink.pendingIfFresh(location: _pending, heldAt: _pendingAt, now: DateTime.now());
    if (fresh == null && _pending != null) {
      clearPending();
    }
    return fresh;
  }

  void start() {
    _subscription ??= AppLinks().uriLinkStream.listen(_onUri);
  }

  /// Call once [AuthRouterGate.completeLaunch] has finished so links may navigate.
  void markReady() => _ready = true;

  /// Clears the held location without navigating.
  void clearPending() {
    _pending = null;
    _pendingAt = null;
  }

  @visibleForTesting
  void debugSetPending(String location, {DateTime? heldAt}) {
    _pending = location;
    _pendingAt = heldAt ?? DateTime.now();
  }

  Future<void> _onUri(Uri uri) async {
    final location = AppDeepLink.locationFrom(uri);
    if (location == null) {
      return;
    }
    _pending = location;
    _pendingAt = DateTime.now();
    if (!_ready) {
      return;
    }
    await _openPending();
  }

  Future<void> _openPending() async {
    final location = pending;
    if (location == null) {
      return;
    }

    final session = await _getAuthSession().first;
    if (!session.isSignedIn && !AppDeepLink.isPublic(location, _publicPaths)) {
      // Hold for AuthRouterGate after sign-in. Do not go() — that would show home first.
      return;
    }
    _openLocation(location);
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
