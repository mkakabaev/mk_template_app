import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/io.dart';

import 'package:core/core.dart';

import '../../backend_session.dart';
import '../../client_device_tag.dart';
import '../dtos/like_subscription_message_dto.dart';
import '../realtime_client.dart';

typedef _LikeScope = ({LikeSocketScope scope, String id});

class WebSocketRealtimeClient extends RealtimeClient {
  static const _reconnectDelay = Duration(seconds: 1);
  static const _policyViolationCloseCode = 1008; // RFC 6455

  final String _realtimeUrlString;
  final BackendSession _session;
  final ClientDeviceTag? _deviceTag;
  final _events = PublishSubject<LikeEventDto>();
  final _subscriptions = <_LikeScope>{};
  StreamSubscription<BackendCredentials?>? _credentialsSub;
  StreamSubscription<Object?>? _messagesSubscription; // ignore: cancel_subscriptions
  IOWebSocketChannel? _channel;
  Timer? _reconnectTimer;
  String? _token;
  var _generation = 0;
  var _ready = false;
  var _failureGeneration = -1;

  @override
  Stream<LikeEventDto> get likeChanges => _events.stream;

  WebSocketRealtimeClient({
    required String realtimeUrlString,
    required BackendSession session,
    ClientDeviceTag? deviceTag,
  }) : _realtimeUrlString = realtimeUrlString,
       _session = session,
       _deviceTag = deviceTag {
    _credentialsSub = _session.credentials.listen((credentials) {
      if (credentials != _session.credentials.value) {
        return;
      }
      if (credentials == null) {
        if (_token != null) {
          _subscriptions.clear();
        }
        _token = null;
        _generation++;
        _reconnectTimer?.cancel();
        unawaited(_closeChannel());
        return;
      }
      if (_token == credentials.token && _ready) {
        return;
      }
      _token = credentials.token;
      unawaited(_open());
    });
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
    _generation++;
    _token = null;
    _subscriptions.clear();
    _reconnectTimer?.cancel();
    await _credentialsSub?.cancel();
    await _closeChannel();
    await _events.close();
  }

  void _add(_LikeScope scope) {
    if (!_subscriptions.add(scope) || !_ready) {
      return;
    }
    _send(.subscribe, scope.scope, [scope.id]);
  }

  void _remove(_LikeScope scope) {
    if (!_subscriptions.remove(scope) || !_ready) {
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
    final channel = _channel;
    if (!_ready || channel == null || ids.isEmpty) {
      return;
    }
    final message = LikeSubscriptionMessageDto(
      type: type,
      scope: scope,
      userIds: scope == .userPosts ? ids : null,
      postIds: scope == .postComments ? ids : null,
    );
    try {
      channel.sink.add(jsonEncode(message.toJson()));
    } catch (_) {
      _onSocketEnded(_generation, authRejected: false);
    }
  }

  Future<void> _open() async {
    final generation = ++_generation;
    _reconnectTimer?.cancel();
    _ready = false;
    await _closeChannel();
    final token = _token;
    if (token == null || generation != _generation) {
      return;
    }

    final headers = <String, dynamic>{'Authorization': 'Bearer $token'};
    _deviceTag?.applyTag(headers);

    final channel = IOWebSocketChannel.connect(_realtimeUrlString, headers: headers);
    _channel = channel;
    _messagesSubscription = channel.stream.listen(
      _onData,
      onError: (_, _) => _onSocketEnded(generation, authRejected: false),
      onDone: () => _onSocketEnded(generation, authRejected: channel.closeCode == _policyViolationCloseCode),
    );
    try {
      await channel.ready;
    } catch (_) {
      if (generation != _generation) {
        return;
      }
      await _closeChannel();
      if (generation == _generation) {
        _scheduleReconnect();
      }
      return;
    }
    if (generation != _generation) {
      return;
    }
    final closeCode = channel.closeCode;
    if (closeCode != null) {
      await _finishClosedHandshake(generation, closeCode);
      return;
    }

    _ready = true;
    _replay();
  }

  Future<void> _finishClosedHandshake(int generation, int closeCode) async {
    await _closeChannel();
    if (generation != _generation || _token == null) {
      return;
    }
    if (closeCode == _policyViolationCloseCode) {
      await _recoverAuth(generation);
      return;
    }
    _scheduleReconnect();
  }

  void _onSocketEnded(int generation, {required bool authRejected}) {
    if (generation != _generation || !_ready || _failureGeneration == generation) {
      return;
    }
    _ready = false;
    _failureGeneration = generation;
    unawaited(_failSocket(generation, authRejected: authRejected));
  }

  Future<void> _failSocket(int generation, {required bool authRejected}) async {
    await _closeChannel();
    if (generation != _generation || _token == null) {
      return;
    }
    if (authRejected) {
      await _recoverAuth(generation);
      return;
    }
    _scheduleReconnect();
  }

  Future<void> _recoverAuth(int generation) async {
    if (generation != _generation || _token == null) {
      return;
    }
    final result = await _session.refreshSession();
    if (generation != _generation || _token == null || result.isValue) {
      return;
    }
    if (result.requiredError.type case MyErrorType.offline || MyErrorType.network || MyErrorType.other) {
      _schedule(() => unawaited(_recoverAuth(generation)));
    }
  }

  void _onData(Object? data) {
    if (data is! String) {
      return;
    }
    final message = _decodeUpdated(data);
    if (message == null || message.type != .updated) {
      return;
    }
    for (final item in message.items) {
      _events.add(item);
    }
  }

  LikeUpdatedMessageDto? _decodeUpdated(String data) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map) {
        return null;
      }
      return LikeUpdatedMessageDto.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  void _scheduleReconnect() => _schedule(() => unawaited(_open()));

  void _schedule(void Function() action) {
    _reconnectTimer?.cancel();
    if (_token == null) {
      return;
    }
    _reconnectTimer = Timer(_reconnectDelay, action);
  }

  Future<void> _closeChannel() async {
    _ready = false;
    final (messages, channel) = (_messagesSubscription, _channel);
    _messagesSubscription = null;
    _channel = null;
    await messages?.cancel();
    await channel?.sink.close();
  }
}
