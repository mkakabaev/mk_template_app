import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/services/backend_client/api_client/dtos/dtos.dart';
import 'package:app/services/backend_client/realtime/graphql/graphql_realtime_client.dart';
import 'package:core/core.dart';

import '../../../support/fakes/api_client_fake.dart';
import '../../../support/fakes/backend_session_fake.dart';

void main() {
  test('auth rejection refreshes and replays subscriptions on the new token', () async {
    final server = await _GraphqlSocketServer.start();
    final session = FakeBackendSession();
    final api = FakeApiClient(session: session);
    final client = GraphqlRealtimeClient(realtimeUrlString: _gqlUrl(server.port), session: session);
    api.refreshResult = Result.value(
      const SignInResponseDto(username: 'u', token: 'new', refreshToken: 'r', userId: 'u'),
    );

    client.subscribeUserPosts('user-1');
    session.setCredentials((token: 'old', refreshToken: 'r', userId: 'u'));

    final rejected = await server.nextPeer().timeout(const Duration(seconds: 5));
    await rejected.waitForInit(token: 'old', reject: true);

    await _until(() => api.refreshTokens.length == 1);
    final accepted = await server.nextPeer().timeout(const Duration(seconds: 5));
    await accepted.waitForInit(token: 'new');
    final subscribe = await accepted.waitForSubscribe();
    expect(subscribe.variables['userId'], 'user-1');

    await client.dispose();
    await session.dispose();
    await server.close();
  });

  test('a dropped socket reconnects and replays subscriptions added while down', () async {
    final server = await _GraphqlSocketServer.start();
    final session = FakeBackendSession();
    final api = FakeApiClient(session: session);
    final client = GraphqlRealtimeClient(realtimeUrlString: _gqlUrl(server.port), session: session);

    session.setCredentials((token: 'tok', refreshToken: 'r', userId: 'u'));
    final first = await server.nextPeer().timeout(const Duration(seconds: 5));
    await first.waitForInit(token: 'tok');
    client.subscribeUserPosts('user-1');
    final firstSub = await first.waitForSubscribe();
    expect(firstSub.variables['userId'], 'user-1');

    await first.close();
    client.subscribeUserPosts('user-2');

    final second = await server.nextPeer().timeout(const Duration(seconds: 5));
    await second.waitForInit(token: 'tok');
    expect(api.refreshTokens, isEmpty);
    final subs = await second.waitForSubscribes(count: 2);
    expect(subs.map((item) => item.variables['userId']).toSet(), {'user-1', 'user-2'});

    await client.dispose();
    await session.dispose();
    await server.close();
  });
}

String _gqlUrl(int port) => 'ws://127.0.0.1:$port/graphql';

Future<void> _until(bool Function() done) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('timed out');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

class _SubscribeMessage {
  _SubscribeMessage({required this.id, required this.variables});

  final String id;
  final Map<String, dynamic> variables;
}

class _GraphqlSocketServer {
  _GraphqlSocketServer(this._server);

  final HttpServer _server;
  final _peers = <_GraphqlPeer>[];
  final _waiters = <Completer<_GraphqlPeer>>[];

  int get port => _server.port;

  static Future<_GraphqlSocketServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final self = _GraphqlSocketServer(server);
    server.listen((request) async {
      if (!WebSocketTransformer.isUpgradeRequest(request)) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
        return;
      }
      final socket = await WebSocketTransformer.upgrade(
        request,
        protocolSelector: (protocols) {
          if (protocols.contains('graphql-transport-ws')) {
            return 'graphql-transport-ws';
          }
          return protocols.isNotEmpty ? protocols.first : null;
        },
      );
      final peer = _GraphqlPeer.attach(socket);
      if (self._waiters.isNotEmpty) {
        self._waiters.removeAt(0).complete(peer);
      } else {
        self._peers.add(peer);
      }
    });
    return self;
  }

  Future<_GraphqlPeer> nextPeer() {
    if (_peers.isNotEmpty) {
      return Future.value(_peers.removeAt(0));
    }
    final waiter = Completer<_GraphqlPeer>();
    _waiters.add(waiter);
    return waiter.future;
  }

  Future<void> close() => _server.close(force: true);
}

class _GraphqlPeer {
  static _GraphqlPeer attach(WebSocket socket) => _GraphqlPeer._(socket);

  final WebSocket _socket;
  final _messages = <String>[];
  final _waiters = <Completer<void>>[];

  _GraphqlPeer._(this._socket) {
    _socket.listen((data) {
      final text = data is String ? data : utf8.decode(data as List<int>);
      _messages.add(text);
      _notify();
    }, onError: (_, _) {});
  }

  Future<void> close([int? code]) => _socket.close(code);

  Future<void> waitForInit({required String token, bool reject = false}) async {
    final message = await _waitForType('connection_init');
    final payload = message['payload'];
    expect(payload, isA<Map<dynamic, dynamic>>());
    final auth = (payload as Map)['Authorization'] as String?;
    expect(auth, 'Bearer $token');
    if (reject) {
      await _socket.close(4403);
      return;
    }
    _socket.add(jsonEncode({'type': 'connection_ack'}));
  }

  Future<_SubscribeMessage> waitForSubscribe() async {
    final message = await _waitForType('subscribe');
    return _parseSubscribe(message);
  }

  Future<List<_SubscribeMessage>> waitForSubscribes({required int count}) async {
    final found = <_SubscribeMessage>[];
    while (found.length < count) {
      found.add(await waitForSubscribe());
    }
    return found;
  }

  _SubscribeMessage _parseSubscribe(Map<String, dynamic> message) {
    final payload = message['payload'] as Map<String, dynamic>;
    final variables = (payload['variables'] as Map<String, dynamic>?) ?? {};
    return _SubscribeMessage(id: message['id'] as String, variables: variables);
  }

  Future<Map<String, dynamic>> _waitForType(String type) async {
    while (true) {
      for (var index = 0; index < _messages.length; index += 1) {
        final decoded = jsonDecode(_messages[index]) as Map<String, dynamic>;
        if (decoded['type'] == type) {
          _messages.removeAt(index);
          return decoded;
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  void _notify() {
    if (_waiters.isEmpty) {
      return;
    }
    for (final waiter in _waiters.toList()) {
      if (!waiter.isCompleted) {
        waiter.complete();
      }
    }
    _waiters.clear();
  }
}
