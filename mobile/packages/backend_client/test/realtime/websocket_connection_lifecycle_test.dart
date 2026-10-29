import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:backend_client/src/realtime/web_socket/websocket_connection_lifecycle.dart';

void main() {
  test('scheduleReconnect uses backoff and calls onOpen when session exists', () async {
    var opens = 0;
    final lifecycle = WebSocketConnectionLifecycle(
      hasSession: () => true,
      onOpen: () => opens += 1,
      random: _FixedRandom(),
    );

    lifecycle.scheduleReconnect();
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(opens, 1);

    lifecycle.scheduleReconnect();
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(opens, 1);
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    expect(opens, 2);

    lifecycle.dispose();
  });

  test('onAppResumed debounces and reopens even when previously ready', () async {
    var opens = 0;
    final lifecycle = WebSocketConnectionLifecycle(
      hasSession: () => true,
      onOpen: () => opens += 1,
      random: _FixedRandom(),
    );

    lifecycle.onAppResumed();
    lifecycle.onAppResumed();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(opens, 1);

    lifecycle.onAppResumed();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(opens, 2);

    lifecycle.dispose();
  });

  test('schedule is a no-op without a session', () async {
    var opens = 0;
    final lifecycle = WebSocketConnectionLifecycle(
      hasSession: () => false,
      onOpen: () => opens += 1,
      random: _FixedRandom(),
    );

    lifecycle.scheduleReconnect();
    lifecycle.onAppResumed();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(opens, 0);

    lifecycle.dispose();
  });

  test('bumpGeneration invalidates prior stamps via isCurrent', () {
    final lifecycle = WebSocketConnectionLifecycle(hasSession: () => true, onOpen: () {}, random: _FixedRandom());

    final first = lifecycle.bumpGeneration();
    expect(lifecycle.isCurrent(first), isTrue);
    final second = lifecycle.bumpGeneration();
    expect(lifecycle.isCurrent(first), isFalse);
    expect(lifecycle.isCurrent(second), isTrue);

    lifecycle.dispose();
  });

  test('isActive requires both current generation and hasSession', () {
    var hasSession = true;
    final lifecycle = WebSocketConnectionLifecycle(hasSession: () => hasSession, onOpen: () {}, random: _FixedRandom());

    final generation = lifecycle.bumpGeneration();
    expect(lifecycle.isActive(generation), isTrue);
    hasSession = false;
    expect(lifecycle.isActive(generation), isFalse);
    hasSession = true;
    lifecycle.bumpGeneration();
    expect(lifecycle.isActive(generation), isFalse);

    lifecycle.dispose();
  });
}

class _FixedRandom implements Random {
  @override
  int nextInt(int max) => 0;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
