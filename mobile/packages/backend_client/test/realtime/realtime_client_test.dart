import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:backend_client/src/api_client/dtos/dtos.dart';
import 'package:backend_client/src/realtime/web_socket/websocket_realtime_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:core/core.dart';

import '../support/fake_backend_session.dart';
import '../support/refresh_credentials_stub.dart';

void main() {
  test('auth rejection refreshes and replays subscriptions on the new token', () async {
    final server = await _SocketServer.start();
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
    await rejected.close(1008);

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
    final server = await _SocketServer.start();
    final session = FakeBackendSession();
    final refresh = RefreshCredentialsStub()
      ..attach(session)
      ..result = Result.error(AppError.network('offline'));
    final client = WebSocketRealtimeClient(realtimeUrlString: _wsUrl(server.port), session: session);

    client.subscribeUserPosts('user-1');
    session.setCredentials((token: 'old', refreshToken: 'r', userId: 'u'));
    final rejected = await server.nextConnection().timeout(const Duration(seconds: 5));
    await rejected.close(1008);

    await _until(() => refresh.refreshTokens.length == 1);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(server.connectionCount, 1);

    refresh.result = Result.value(const SignInResponseDto(username: 'u', token: 'new', refreshToken: 'r', userId: 'u'));
    final accepted = await server.nextConnection().timeout(const Duration(seconds: 5));
    expect(accepted.token, 'new');
    expect(refresh.refreshTokens.length, greaterThanOrEqualTo(2));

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
  _SocketServer(this._server);

  final HttpServer _server;
  final _peers = <_Peer>[];
  final _waiters = <Completer<_Peer>>[];

  int connectionCount = 0;

  int get port => _server.port;

  static Future<_SocketServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final self = _SocketServer(server);
    server.listen((request) async {
      if (!WebSocketTransformer.isUpgradeRequest(request)) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
        return;
      }
      final header = request.headers.value(HttpHeaders.authorizationHeader);
      final token = header == null ? null : RegExp(r'^Bearer (.+)$').firstMatch(header)?.group(1) ?? header;

      final socket = await WebSocketTransformer.upgrade(request);
      self.connectionCount += 1;
      final peer = _Peer.attach(token, socket);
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
  static _Peer attach(String? token, WebSocket socket) => _Peer._(token, socket);

  final String? token;
  final WebSocket _socket;
  final _buffered = <String>[];
  final _waiters = <Completer<String>>[];

  _Peer._(this.token, this._socket) {
    _socket.listen((data) {
      final text = data is String ? data : utf8.decode(data as List<int>);
      if (_waiters.isNotEmpty) {
        _waiters.removeAt(0).complete(text);
      } else {
        _buffered.add(text);
      }
    }, onError: (_, _) {});
  }

  Future<String> nextMessage() {
    if (_buffered.isNotEmpty) {
      return Future.value(_buffered.removeAt(0));
    }
    final waiter = Completer<String>();
    _waiters.add(waiter);
    return waiter.future;
  }

  Future<void> close([int? code]) => _socket.close(code);
}
