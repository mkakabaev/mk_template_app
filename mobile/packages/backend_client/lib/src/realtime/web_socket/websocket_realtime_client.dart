import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:core/core.dart';

import '../../backend_session.dart';
import '../../client_device_tag.dart';
import '../dtos/like_subscription_message_dto.dart';
import '../realtime_client.dart';

import 'websocket_connection_lifecycle.dart';
import 'websocket_live_socket.dart';

typedef _LikeScope = ({LikeSocketScope scope, String id});

/// Like updates over `/ws`: connect → `auth` → subscribe; reconnect via [_lifecycle].
class WebSocketRealtimeClient extends RealtimeClient {
  final String _realtimeUrlString;
  final BackendSession _session;
  final ClientDeviceTag? _deviceTag;
  final _likeChanges = PublishSubject<LikeEventDto>();
  final _subscriptions = <_LikeScope>{};
  late final WebSocketConnectionLifecycle _lifecycle;

  StreamSubscription<BackendCredentials?>? _credentialsSub;
  StreamSubscription<void>? _appResumedSub;
  WebSocketLiveSocket? _live;
  String? _token;
  String? _userId;

  bool get _isReady => _live?.isReady ?? false;

  @override
  Stream<LikeEventDto> get likeChanges => _likeChanges.stream;

  WebSocketRealtimeClient({
    required String realtimeUrlString,
    required BackendSession session,
    ClientDeviceTag? deviceTag,
    Stream<void>? appResumed,
  }) : _realtimeUrlString = realtimeUrlString,
       _session = session,
       _deviceTag = deviceTag {
    _lifecycle = WebSocketConnectionLifecycle(hasSession: () => _token != null, onOpen: _open);
    _appResumedSub = appResumed?.listen((_) => _lifecycle.onAppResumed());
    _credentialsSub = _session.credentials.listen(_onCredentials);
  }

  @override
  void subscribeUserPosts(String userId) => _add((scope: .userPosts, id: userId));

  @override
  void unsubscribeUserPosts(String userId) => _remove((scope: .userPosts, id: userId));

  @override
  void subscribePostComments(String postId) => _add((scope: .postComments, id: postId));

  @override
  void unsubscribePostComments(String postId) => _remove((scope: .postComments, id: postId));

  @override
  Future<void> dispose() async {
    _lifecycle.dispose();
    _token = null;
    _userId = null;
    _subscriptions.clear();
    await _appResumedSub?.cancel();
    await _credentialsSub?.cancel();
    await _dropLive();
    await _likeChanges.close();
  }

  void _onCredentials(BackendCredentials? credentials) {
    if (credentials != _session.credentials.value) {
      return;
    }
    if (credentials == null) {
      if (_token != null) {
        _subscriptions.clear();
      }
      _token = null;
      _userId = null;
      _lifecycle.cancelScheduled();
      unawaited(_dropLive());
      return;
    }
    if (_token == credentials.token && _isReady) {
      return;
    }
    final sameUser = _userId == credentials.userId;
    _token = credentials.token;
    _userId = credentials.userId;
    if (sameUser && _isReady) {
      _reauthInPlace();
      return;
    }

    _open();
  }

  void _add(_LikeScope scope) {
    if (!_subscriptions.add(scope) || !_isReady) {
      return;
    }
    _send(.subscribe, scope.scope, [scope.id]);
  }

  void _remove(_LikeScope scope) {
    if (!_subscriptions.remove(scope) || !_isReady) {
      return;
    }
    _send(.unsubscribe, scope.scope, [scope.id]);
  }

  void _replay() {
    final idsByScope = <LikeSocketScope, List<String>>{};
    for (final scope in _subscriptions) {
      (idsByScope[scope.scope] ??= []).add(scope.id);
    }
    for (final entry in idsByScope.entries) {
      _send(.subscribe, entry.key, entry.value);
    }
  }

  void _send(LikeSocketMessageType type, LikeSocketScope scope, List<String> ids) {
    if (ids.isEmpty) {
      return;
    }
    final message = LikeSubscriptionMessageDto(
      type: type,
      scope: scope,
      userIds: scope == .userPosts ? ids : null,
      postIds: scope == .postComments ? ids : null,
    );

    _live?.send(message.toJson());
  }

  /// Full connect: bump generation → socket → `auth` → replay likes.
  void _open() async {
    final generation = _lifecycle.bumpGeneration();
    await _dropLive();

    if (!_lifecycle.isActive(generation)) {
      return;
    }

    final token = _token;
    if (token == null) {
      assert(false, 'assertion_20261029_543736');
      return;
    }

    late final WebSocketLiveSocket live;
    WebSocketChannel? channel;
    try {
      channel = WebSocketChannel.connect(Uri.parse(_realtimeUrlString));
      live = _live = WebSocketLiveSocket(
        generation: generation,
        channel: channel,
        deviceTag: _deviceTag,
        onData: _onData,
        onErrorOrDone: (live, authRejected) {
          unawaited(_failLive(live, authRejected: authRejected));
        },
      );
    } catch (_) {
      // Connect/construct failed before `_live` ownership — close the bare channel.
      unawaited(channel?.sink.close());
      if (_lifecycle.isActive(generation)) {
        _lifecycle.scheduleReconnect();
      }
      return;
    }

    try {
      switch (await live.authenticate(token: token)) {
        case .success:
          if (!identical(_live, live)) {
            // Superseded by a newer open/sign-out that already dropped this socket.
            return;
          }
          if (!_lifecycle.isActive(generation)) {
            // Still the owner (e.g. client dispose raced past authenticate) — release.
            await _dropLive();
            return;
          }
          _lifecycle.resetBackoff();
          live.markReady();
          _replay();

        case .failure:
          await _failLive(live, authRejected: false);

        case .failureAuthRejected:
          await _failLive(live, authRejected: true);
      }
    } catch (_) {
      await _failLive(live, authRejected: false);
    }
  }

  /// Same user, new access token: `auth` again without tearing down likes.
  void _reauthInPlace() async {
    final live = _live;
    final token = _token;
    if (live == null || !live.isReady || token == null) {
      _open();
      return;
    }
    final result = await live.sendAuthAndWait(token: token);
    if (!identical(_live, live)) {
      return;
    }
    if (!live.isReady) {
      // Peer close already routed through onErrorOrDone → _failLive.
      return;
    }
    if (!_lifecycle.isCurrent(live.generation)) {
      await _dropLive();
      return;
    }
    switch (result) {
      case .success:
        return;
      case .failure:
        await _failLive(live, authRejected: false);
      case .failureAuthRejected:
        await _failLive(live, authRejected: true);
    }
  }

  Future<void> _failLive(WebSocketLiveSocket live, {required bool authRejected}) async {
    if (!identical(_live, live)) {
      return;
    }
    await _dropLive();
    if (!_lifecycle.isActive(live.generation)) {
      return;
    }
    if (authRejected) {
      await _recoverAuth(live.generation);
      return;
    }
    _lifecycle.scheduleReconnect();
  }

  Future<void> _recoverAuth(int generation) async {
    if (!_lifecycle.isActive(generation)) {
      return;
    }
    final result = await _session.refreshSession();
    if (!_lifecycle.isActive(generation) || result.isValue) {
      return;
    }
    if (result.requiredError.type case .network || .other) {
      _lifecycle.schedule(() => unawaited(_recoverAuth(generation)));
    }
  }

  void _onData(Map<String, dynamic> map) {
    if (map['type'] != LikeSocketMessageType.updated.wire) {
      return;
    }
    final message = _decodeUpdated(map);
    if (message == null) {
      return;
    }
    for (final item in message.items) {
      _likeChanges.add(item);
    }
  }

  LikeUpdatedMessageDto? _decodeUpdated(Map<String, dynamic> map) {
    try {
      return LikeUpdatedMessageDto.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> _dropLive() async {
    final live = _live;
    _live = null;
    await live?.dispose();
  }
}
