import 'dart:async';

import 'package:graphql/client.dart';

import 'package:core/core.dart';

import '../../api_client/graphql/graphql_dtos/post_comment_likes.graphql.dart';
import '../../api_client/graphql/graphql_dtos/user_post_likes.graphql.dart';
import '../../backend_session.dart';
import '../../client_device_tag.dart';
import '../dtos/like_subscription_message_dto.dart';
import '../realtime_client.dart';

typedef _LikeScope = ({LikeSocketScope scope, String id});

/// GraphQL `graphql-transport-ws` subscriptions for like updates.
class GraphqlRealtimeClient extends RealtimeClient {
  static const _reconnectDelay = Duration(seconds: 1);

  final String _realtimeUrlString;
  final BackendSession _session;
  final ClientDeviceTag? _deviceTag;
  final _events = PublishSubject<LikeEventDto>();
  final _subscriptions = <_LikeScope>{};
  final _activeSubs = <_LikeScope, StreamSubscription<QueryResult<Object?>>>{};

  StreamSubscription<BackendCredentials?>? _credentialsSub;
  StreamSubscription<void>? _appResumedSub;
  StreamSubscription<SocketConnectionState>? _connectionSub;
  WebSocketLink? _link;
  GraphQLClient? _client;
  Timer? _reconnectTimer;
  String? _token;
  var _generation = 0;
  var _ready = false;
  var _failureGeneration = -1;
  SocketConnectionState? _lastConnectionState;

  @override
  Stream<LikeEventDto> get likeChanges => _events.stream;

  GraphqlRealtimeClient({
    required String realtimeUrlString,
    required BackendSession session,
    ClientDeviceTag? deviceTag,
    Stream<void>? appResumed,
  }) : _realtimeUrlString = realtimeUrlString,
       _session = session,
       _deviceTag = deviceTag {
    if (appResumed != null) {
      _appResumedSub = appResumed.listen((_) {
        if (_token == null) {
          return;
        }
        unawaited(_open());
      });
    }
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
        unawaited(_tearDownClient());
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
    await _appResumedSub?.cancel();
    await _credentialsSub?.cancel();
    await _tearDownClient();
    await _events.close();
  }

  void _add(_LikeScope scope) {
    if (!_subscriptions.add(scope)) {
      return;
    }
    if (_ready) {
      unawaited(_startScope(scope));
    }
  }

  void _remove(_LikeScope scope) {
    if (!_subscriptions.remove(scope)) {
      return;
    }
    unawaited(_cancelScope(scope));
  }

  void _replay() {
    for (final scope in _subscriptions) {
      unawaited(_startScope(scope));
    }
  }

  Future<void> _open() async {
    final generation = ++_generation;
    _reconnectTimer?.cancel();
    _ready = false;
    await _tearDownClient();
    final token = _token;
    if (token == null || generation != _generation) {
      return;
    }

    final headers = <String, dynamic>{};
    _deviceTag?.applyTag(headers);

    final link = WebSocketLink(
      _realtimeUrlString,
      subProtocol: GraphQLProtocol.graphqlTransportWs,
      config: SocketClientConfig(
        autoReconnect: false,
        initialPayload: () => {'Authorization': 'Bearer $_token'},
        headers: headers.isEmpty ? null : headers,
      ),
    );
    _link = link;
    _client = GraphQLClient(
      link: link,
      cache: GraphQLCache(store: InMemoryStore()),
    );
    link.connectOrReconnect();
    _watchConnection(generation);

    if (generation != _generation) {
      return;
    }

    _ready = true;
    _replay();
  }

  void _watchConnection(int generation) {
    unawaited(_connectionSub?.cancel());
    _lastConnectionState = null;
    final socketClient = _link?.getSocketClient;
    if (socketClient == null) {
      return;
    }
    _connectionSub = socketClient.connectionState.listen((state) {
      if (generation != _generation) {
        return;
      }
      if (_lastConnectionState != null &&
          _lastConnectionState != .notConnected &&
          state == .notConnected &&
          _token != null &&
          _failureGeneration != generation) {
        // Auth reject during connection_init leaves the socket in handshake (never connected).
        final authRejected = _lastConnectionState == .handshake;
        unawaited(_failConnection(generation, authRejected: authRejected));
      }
      _lastConnectionState = state;
    });
  }

  Future<void> _failConnection(int generation, {required bool authRejected}) async {
    if (generation != _generation || _failureGeneration == generation) {
      return;
    }
    _failureGeneration = generation;
    await _tearDownClient();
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
    if (result.requiredError.type case .network || .other) {
      _schedule(() => unawaited(_recoverAuth(generation)));
    }
  }

  Future<void> _startScope(_LikeScope scope) async {
    final generation = _generation;
    final client = _client;
    if (!_ready || client == null || _activeSubs.containsKey(scope)) {
      return;
    }

    await _cancelScope(scope);
    if (generation != _generation) {
      return;
    }

    _activeSubs[scope] = switch (scope.scope) {
      .userPosts =>
        client
            .subscribe$UserPostLikes(
              Options$Subscription$UserPostLikes(variables: Variables$Subscription$UserPostLikes(userId: scope.id)),
            )
            .listen(
              (result) => _onUserPostLikesResult(result, generation),
              onError: (_, _) => unawaited(_failConnection(generation, authRejected: false)),
              onDone: () => unawaited(_failConnection(generation, authRejected: false)),
            ),

      .postComments =>
        client
            .subscribe$PostCommentLikes(
              Options$Subscription$PostCommentLikes(
                variables: Variables$Subscription$PostCommentLikes(postId: scope.id),
              ),
            )
            .listen(
              (result) => _onPostCommentLikesResult(result, generation),
              onError: (_, _) => unawaited(_failConnection(generation, authRejected: false)),
              onDone: () => unawaited(_failConnection(generation, authRejected: false)),
            ),
    };
  }

  void _onUserPostLikesResult(QueryResult<Subscription$UserPostLikes> result, int generation) {
    if (generation != _generation) {
      return;
    }
    if (result.hasException) {
      unawaited(_failConnection(generation, authRejected: _isAuthError(result)));
      return;
    }
    final event = result.parsedData?.userPostLikes;
    if (event != null) {
      _events.add(_mapEvent(event.targetType, event.targetId, event.likesCount, event.likedByMe));
    }
  }

  void _onPostCommentLikesResult(QueryResult<Subscription$PostCommentLikes> result, int generation) {
    if (generation != _generation) {
      return;
    }
    if (result.hasException) {
      unawaited(_failConnection(generation, authRejected: _isAuthError(result)));
      return;
    }
    final event = result.parsedData?.postCommentLikes;
    if (event != null) {
      _events.add(_mapEvent(event.targetType, event.targetId, event.likesCount, event.likedByMe));
    }
  }

  bool _isAuthError(QueryResult<Object?> result) {
    final linkException = result.exception?.linkException;
    if (linkException is ServerException) {
      final code = linkException.originalException?.toString() ?? '';
      if (code.contains('4403') || code.contains('Forbidden')) {
        return true;
      }
    }
    for (final error in result.exception?.graphqlErrors ?? const []) {
      final extensions = error.extensions;
      if (extensions?['code'] == 'NOT_AUTHENTICATED' || extensions?['code'] == 'INVALID_TOKEN') {
        return true;
      }
    }
    return false;
  }

  LikeEventDto _mapEvent(String targetType, String targetId, int likesCount, bool likedByMe) {
    return LikeEventDto(
      targetType: targetType == 'comment' ? .comment : .post,
      targetId: targetId,
      likesCount: likesCount,
      likedByMe: likedByMe,
    );
  }

  Future<void> _cancelScope(_LikeScope scope) async {
    final sub = _activeSubs.remove(scope);
    await sub?.cancel();
  }

  Future<void> _tearDownClient() async {
    _ready = false;
    await _connectionSub?.cancel();
    _connectionSub = null;
    _lastConnectionState = null;
    final subs = _activeSubs.values.toList();
    _activeSubs.clear();
    for (final sub in subs) {
      await sub.cancel();
    }
    final link = _link;
    _link = null;
    _client = null;
    if (link != null) {
      await link.dispose();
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
}
