import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/services/backend_client/api_client/dtos/dtos.dart';
import 'package:app/services/backend_client/backend_session.dart';
import 'package:core/core.dart';

void main() {
  late BackendSession session;
  late List<AppError> errors;
  late StreamSubscription<AppError> errorsSub;

  setUp(() {
    session = BackendSession();
    errors = [];
    errorsSub = session.errors.listen(errors.add);
  });

  tearDown(() async {
    await errorsSub.cancel();
    await session.dispose();
  });

  const original = (token: 'access', refreshToken: 'refresh', userId: 'user');

  test('one refused refresh signs out once when several callers wait', () async {
    session.setCredentials(original);
    var calls = 0;
    session.attachRefreshCredentials((_) async {
      calls += 1;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return Result.error(AppError('expired', type: .tokenExpired));
    });

    final results = await Future.wait([session.refreshSession(), session.refreshSession()]);

    expect(calls, 1);
    for (final result in results) {
      expect(result.isError, isTrue);
      expect(result.requiredError.type, AppErrorType.unauthorized);
    }
    await pumpEventQueue();
    expect(errors, hasLength(1));
    expect(errors.single.type, AppErrorType.unauthorized);
  });

  test('a refresh that finishes after sign-out does not restore credentials', () async {
    session.setCredentials(original);
    final gate = Completer<void>();
    session.attachRefreshCredentials((_) async {
      await gate.future;
      return Result.value(
        const SignInResponseDto(username: 'ada', token: 'new-access', refreshToken: 'new-refresh', userId: 'user'),
      );
    });

    final pending = session.refreshSession();
    session.setCredentials(null);
    gate.complete();
    final result = await pending;

    expect(result.isError, isTrue);
    expect(result.requiredError.type, AppErrorType.unauthorized);
    expect(session.credentials.value, isNull);
    await pumpEventQueue();
    expect(errors, isEmpty);
  });

  test('a refresh that finishes after a newer sign-in keeps the newer credentials', () async {
    session.setCredentials(original);
    final gate = Completer<void>();
    session.attachRefreshCredentials((_) async {
      await gate.future;
      return Result.value(
        const SignInResponseDto(username: 'ada', token: 'stale-access', refreshToken: 'stale-refresh', userId: 'user'),
      );
    });

    final pending = session.refreshSession();
    const newer = (token: 'other-access', refreshToken: 'other-refresh', userId: 'other');
    session.setCredentials(newer);
    gate.complete();
    final result = await pending;

    expect(result.isError, isTrue);
    expect(session.credentials.value, newer);
    await pumpEventQueue();
    expect(errors, isEmpty);
  });

  test('a successful refresh publishes the new credentials', () async {
    session.setCredentials(original);
    session.attachRefreshCredentials(
      (_) async => Result.value(
        const SignInResponseDto(username: 'ada', token: 'new-access', refreshToken: 'new-refresh', userId: 'user'),
      ),
    );

    final result = await session.refreshSession();

    expect(result.isValue, isTrue);
    expect(session.credentials.value, (token: 'new-access', refreshToken: 'new-refresh', userId: 'user'));
    await pumpEventQueue();
    expect(errors, isEmpty);
  });
}
