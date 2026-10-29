import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:backend_client/src/api_client/dtos/dtos.dart';
import 'package:backend_client/src/realtime/web_socket/websocket_realtime_client.dart';
import 'package:backend_client/testing.dart';
import 'package:core/core.dart';

import '../support/refresh_credentials_stub.dart';

void main() {
  test('auth rejection refreshes and replays subscriptions on the new token', () async {
    final server = await _SocketServer.start(rejectTokens: {'old'});
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()
      ..attach(session)
      ..result = Result.value(const SignInResponseDto(username: 'u', token: 'new', refreshToken: 'r', userId: 'u'));
    final client = WebSocketRealtimeClient(realtimeUrlString: _wsUrl(server.port), session: session);

    client.subscribeUserPosts('user-1');
    session.setCredentials((token: 'old', refreshToken: 'r', userId: 'u'));

    final rejected = await server.nextConnection().timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw StateError(
        'no first connection refresh=${refresh.refreshTokens.length} connections=${server.connectionCount}',
      ),
    );
    expect(rejected.token, 'old');
    await rejected.expectClosed();

    await _until(() => refresh.refreshTokens.length == 1);
    final accepted = await server.nextConnection().timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw StateError(
        'no second connection refresh=${refresh.refreshTokens.length} connections=${server.connectionCount}',
      ),
    );
    expect(accepted.token, 'new');
    final message =
        jsonDecode(await accepted.nextMessage().timeout(const Duration(seconds: 5))) as Map<String, dynamic>;
    expect(message['type'], 'likes.subscribe');
    expect(message['userIds'], ['user-1']);

    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(server.connectionCount, 2);
    expect(refresh.refreshTokens, ['r']);

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('token refresh while ready reauths in place without a second connection', () async {
    final server = await _SocketServer.start();
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()..attach(session);
    final client = WebSocketRealtimeClient(realtimeUrlString: _wsUrl(server.port), session: session);

    session.setCredentials((token: 'tok', refreshToken: 'r', userId: 'u'));
    final first = await server.nextConnection().timeout(const Duration(seconds: 5));
    expect(first.token, 'tok');
    client.subscribeUserPosts('user-1');
    final subscribed =
        jsonDecode(await first.nextMessage().timeout(const Duration(seconds: 5))) as Map<String, dynamic>;
    expect(subscribed['userIds'], ['user-1']);

    session.setCredentials((token: 'tok2', refreshToken: 'r', userId: 'u'));
    expect(await first.nextAuth().timeout(const Duration(seconds: 5)), 'tok2');
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(server.connectionCount, 1);
    expect(refresh.refreshTokens, isEmpty);

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('a dropped socket reconnects and replays subscriptions added while down', () async {
    final server = await _SocketServer.start();
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()..attach(session);
    final client = WebSocketRealtimeClient(realtimeUrlString: _wsUrl(server.port), session: session);

    session.setCredentials((token: 'tok', refreshToken: 'r', userId: 'u'));
    final first = await server.nextConnection().timeout(const Duration(seconds: 5));
    client.subscribeUserPosts('user-1');
    final subscribed =
        jsonDecode(await first.nextMessage().timeout(const Duration(seconds: 5))) as Map<String, dynamic>;
    expect(subscribed['userIds'], ['user-1']);

    await first.close();
    client.subscribeUserPosts('user-2');

    final second = await server.nextConnection().timeout(const Duration(seconds: 5));
    expect(second.token, 'tok');
    expect(refresh.refreshTokens, isEmpty);
    final replay = jsonDecode(await second.nextMessage().timeout(const Duration(seconds: 5))) as Map<String, dynamic>;
    expect(replay['userIds'], ['user-1', 'user-2']);

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('a rejected socket retries refresh while the network is down', () async {
    final server = await _SocketServer.start(rejectTokens: {'old'});
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()
      ..attach(session)
      ..result = Result.error(AppError.network('offline'));
    final client = WebSocketRealtimeClient(realtimeUrlString: _wsUrl(server.port), session: session);

    client.subscribeUserPosts('user-1');
    session.setCredentials((token: 'old', refreshToken: 'r', userId: 'u'));
    final rejected = await server.nextConnection().timeout(const Duration(seconds: 5));
    await rejected.expectClosed();

    await _until(() => refresh.refreshTokens.length == 1);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(server.connectionCount, 1);

    refresh.result = Result.value(const SignInResponseDto(username: 'u', token: 'new', refreshToken: 'r', userId: 'u'));
    final accepted = await server.nextConnection().timeout(const Duration(seconds: 8));
    expect(accepted.token, 'new');
    expect(refresh.refreshTokens.length, greaterThanOrEqualTo(2));

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('NOT_AUTHENTICATED close reconnects without refreshing', () async {
    final server = await _SocketServer.start(authTimeoutTokens: {'slow'});
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()..attach(session);
    final client = WebSocketRealtimeClient(realtimeUrlString: _wsUrl(server.port), session: session);

    client.subscribeUserPosts('user-1');
    session.setCredentials((token: 'slow', refreshToken: 'r', userId: 'u'));
    final timedOut = await server.nextConnection().timeout(const Duration(seconds: 5));
    expect(timedOut.token, 'slow');
    await timedOut.expectClosed();

    final accepted = await server.nextConnection().timeout(const Duration(seconds: 5));
    expect(accepted.token, 'slow');
    final replay = jsonDecode(await accepted.nextMessage().timeout(const Duration(seconds: 5))) as Map<String, dynamic>;
    expect(replay['userIds'], ['user-1']);
    expect(refresh.refreshTokens, isEmpty);

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('resuming while ready reopens the socket and replays subscriptions', () async {
    final server = await _SocketServer.start();
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()..attach(session);
    final resumed = StreamController<void>.broadcast();
    addTearDown(resumed.close);
    final client = WebSocketRealtimeClient(
      realtimeUrlString: _wsUrl(server.port),
      session: session,
      appResumed: resumed.stream,
    );

    session.setCredentials((token: 'tok', refreshToken: 'r', userId: 'u'));
    final first = await server.nextConnection().timeout(const Duration(seconds: 5));
    client.subscribeUserPosts('user-1');
    await first.nextMessage().timeout(const Duration(seconds: 5));
    expect(server.connectionCount, 1);

    resumed.add(null);
    resumed.add(null);
    final second = await server.nextConnection().timeout(const Duration(seconds: 5));
    final replay = jsonDecode(await second.nextMessage().timeout(const Duration(seconds: 5))) as Map<String, dynamic>;
    expect(server.connectionCount, 2);
    expect(replay['type'], 'likes.subscribe');
    expect(replay['userIds'], ['user-1']);
    expect(refresh.refreshTokens, isEmpty);

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('resuming without a session does not open a socket', () async {
    final server = await _SocketServer.start();
    final session = FakeBackendSession();
    final resumed = StreamController<void>.broadcast();
    addTearDown(resumed.close);
    final client = WebSocketRealtimeClient(
      realtimeUrlString: _wsUrl(server.port),
      session: session,
      appResumed: resumed.stream,
    );

    resumed.add(null);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(server.connectionCount, 0);

    await client.dispose();
    await session.dispose();
    await server.close();
  });
}

String _wsUrl(int port) => 'ws://127.0.0.1:$port/ws';

Future<void> _until(bool Function() done) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('timed out');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

class _SocketServer {
  _SocketServer(this._server, Set<String> rejectTokens, Set<String> authTimeoutTokens)
    : _rejectTokens = rejectTokens,
      _authTimeoutTokens = {...authTimeoutTokens};

  final HttpServer _server;
  final Set<String> _rejectTokens;
  final Set<String> _authTimeoutTokens;
  final _peers = <_Peer>[];
  final _waiters = <Completer<_Peer>>[];

  int connectionCount = 0;

  int get port => _server.port;

  static Future<_SocketServer> start({
    Set<String> rejectTokens = const {},
    Set<String> authTimeoutTokens = const {},
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final self = _SocketServer(server, rejectTokens, authTimeoutTokens);
    server.listen((request) async {
      if (!WebSocketTransformer.isUpgradeRequest(request)) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
        return;
      }

      final socket = await WebSocketTransformer.upgrade(request);
      self.connectionCount += 1;
      final peer = await _Peer.attach(
        socket,
        rejectTokens: self._rejectTokens,
        authTimeoutTokens: self._authTimeoutTokens,
      );
      if (self._waiters.isNotEmpty) {
        self._waiters.removeAt(0).complete(peer);
      } else {
        self._peers.add(peer);
      }
    });
    return self;
  }

  Future<_Peer> nextConnection() {
    if (_peers.isNotEmpty) {
      return Future.value(_peers.removeAt(0));
    }
    final waiter = Completer<_Peer>();
    _waiters.add(waiter);
    return waiter.future;
  }

  Future<void> close() => _server.close(force: true);
}

class _Peer {
  static Future<_Peer> attach(
    WebSocket socket, {
    required Set<String> rejectTokens,
    Set<String> authTimeoutTokens = const {},
  }) async {
    final peer = _Peer._(socket, rejectTokens, authTimeoutTokens);
    await peer._authed.future.timeout(const Duration(seconds: 5));
    return peer;
  }

  final WebSocket _socket;
  final Set<String> _rejectTokens;
  final Set<String> _authTimeoutTokens;
  final _authed = Completer<void>();
  final _buffered = <String>[];
  final _waiters = <Completer<String>>[];
  final _authWaiters = <Completer<String>>[];
  String? token;
  var _closed = false;

  _Peer._(this._socket, this._rejectTokens, this._authTimeoutTokens) {
    _socket.listen(
      (data) {
        final text = data is String ? data : utf8.decode(data as List<int>);
        Map<String, dynamic>? map;
        try {
          final decoded = jsonDecode(text);
          if (decoded is Map) {
            map = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
        if (map != null && map['type'] == 'auth') {
          final header = map['authorization'] as String? ?? '';
          final match = RegExp(r'^Bearer (.+)$').firstMatch(header);
          final nextToken = match?.group(1) ?? header;
          token = nextToken;
          if (!_authed.isCompleted) {
            _authed.complete();
          }
          // Mimic server auth-wait timeout once: 4001 + NOT_AUTHENTICATED (reconnect, no refresh).
          if (_authTimeoutTokens.remove(nextToken)) {
            unawaited(_socket.close(4001, 'NOT_AUTHENTICATED'));
            return;
          }
          if (_rejectTokens.contains(nextToken)) {
            unawaited(_socket.close(4001, 'TOKEN_EXPIRED'));
            return;
          }
          _socket.add(jsonEncode({'type': 'auth.ok'}));
          if (_authWaiters.isNotEmpty) {
            _authWaiters.removeAt(0).complete(nextToken);
          }
          return;
        }
        if (_waiters.isNotEmpty) {
          _waiters.removeAt(0).complete(text);
        } else {
          _buffered.add(text);
        }
      },
      onError: (_, _) {
        if (!_authed.isCompleted) {
          _authed.completeError(StateError('socket error before auth'));
        }
      },
      onDone: () {
        _closed = true;
        if (!_authed.isCompleted) {
          _authed.completeError(StateError('socket closed before auth'));
        }
      },
    );
  }

  Future<String> nextMessage() {
    if (_buffered.isNotEmpty) {
      return Future.value(_buffered.removeAt(0));
    }
    final waiter = Completer<String>();
    _waiters.add(waiter);
    return waiter.future;
  }

  Future<String> nextAuth() {
    final waiter = Completer<String>();
    _authWaiters.add(waiter);
    return waiter.future;
  }

  Future<void> expectClosed() async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (!_closed) {
      if (DateTime.now().isAfter(deadline)) {
        fail('socket did not close');
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  Future<void> close([int? code]) => _socket.close(code);
}
