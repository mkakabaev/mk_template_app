import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';

import 'deep_link_source.dart';
import 'my_go_router.dart';
import 'routes/sign_in.dart';
import 'routes/sign_up.dart';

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
    String routePath;
    if (host.isEmpty) {
      if (path.isEmpty) {
        routePath = '/';
      } else if (path.startsWith('/')) {
        routePath = path;
      } else {
        routePath = '/$path';
      }
    } else if (path.isEmpty || path == '/') {
      routePath = '/$host';
    } else {
      routePath = '/$host$path';
    }

    if (routePath.length > 1) {
      routePath = routePath.replaceFirst(RegExp(r'/$'), '');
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
///
/// [start] reads [DeepLinkSource.getInitialLink] (cold start), then listens to
/// [DeepLinkSource.uriLinkStream] (warm). If the stream re-emits the same URI as
/// the initial link, that first duplicate is skipped once.
@lazySingleton
class DeepLinks {
  final ObserveAuthSessionUseCase _observeAuthSession;
  final SignInRoute _signIn;
  final SignUpRoute _signUp;
  final DeepLinkSource _source;

  String? _pending;
  DateTime? _pendingAt;
  var _ready = false;
  var _started = false;
  StreamSubscription<Uri>? _subscription;

  /// When non-null, the next stream event equal to this URI is ignored (cold-start dedupe).
  Uri? _skipStreamIfEqual;

  DeepLinks(this._observeAuthSession, this._signIn, this._signUp, this._source);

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

  /// Begins listening. Safe to call more than once (no-op after the first).
  ///
  /// Awaits the cold-start URI before subscribing so pending is set before
  /// [markReady] in the usual launch race.
  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;

    final initial = await _source.getInitialLink();
    if (initial != null) {
      _skipStreamIfEqual = initial;
      await _onUri(initial);
    }

    _subscription = _source.uriLinkStream.listen(_onStreamUri);
  }

  /// Cancels the warm-link subscription (tests / GetIt dispose).
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  void _onStreamUri(Uri uri) {
    final skip = _skipStreamIfEqual;
    if (skip != null && uri == skip) {
      _skipStreamIfEqual = null;
      return;
    }
    _skipStreamIfEqual = null;
    unawaited(_onUri(uri));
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

    final session = await _observeAuthSession().first;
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
