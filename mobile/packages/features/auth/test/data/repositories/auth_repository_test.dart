import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mk_kit/mk_kit.dart' hide isEmpty;

import 'package:app_storage/app_storage.dart';
import 'package:auth/auth.dart';
import 'package:auth/src/data/dtos/saved_credentials_dto.dart';
import 'package:auth/src/data/repositories/auth_repository_impl.dart';
import 'package:backend_client/src/api_client/api_client.dart';
import 'package:backend_client/testing.dart';
import 'package:core/core.dart';

void main() {
  const savedKey = 'auth';

  late FakeApiClient api;
  late FakeBackendSession backendSession;
  late SecureStorage storage;

  setUp(() {
    api = FakeApiClient();
    backendSession = FakeBackendSession();
    storage = SecureStorage(provider: MemoryKeyValueStorageProvider());
  });

  tearDown(() async {
    await backendSession.dispose();
  });

  AuthRepositoryImpl buildRepo() => AuthRepositoryImpl(api, backendSession, storage);

  AuthSessionGate gate({Future<void> Function()? work}) {
    return .new(key: 'user_info', label: 'Fetching user info', work: work ?? () => Future.value());
  }

  const response = SignInResponseDto(username: 'ada', token: 'access', refreshToken: 'refresh', userId: '4');

  Future<AuthSession> lastSession(AuthRepositoryImpl repo) async {
    final sessions = <AuthSession>[];
    final sub = repo.authSession.listen(sessions.add);
    addTearDown(sub.cancel);
    await pumpEventQueue();
    return sessions.last;
  }

  group('signIn', () {
    test('maps the request, stores the response, and establishes the session', () async {
      final repo = buildRepo();
      await repo.initialize([gate()]);
      api.signInResult = Result.value(response);

      final result = await repo.signIn(const SignInRequest(username: 'ada', password: 'secret'));

      expect(result.isValue, isTrue);
      expect(api.signInRequests.single.username, 'ada');
      expect(api.signInRequests.single.password, 'secret');
      expect(backendSession.setCredentialsCalls, [(token: 'access', refreshToken: 'refresh', userId: '4')]);
      expect(await storage.getJsonMap(savedKey), {'userId': '4', 'token': 'access', 'refreshToken': 'refresh'});
      expect(await lastSession(repo), isA<AuthSessionSignedIn>().having((s) => s.userId, 'userId', '4'));
    });

    test('returns the API error and does not establish a session', () async {
      final repo = buildRepo();
      await repo.initialize([gate()]);
      final error = AppError('nope', type: .invalidCredentials);
      api.signInResult = Result.error(error);

      final result = await repo.signIn(const SignInRequest(username: 'ada', password: 'wrong'));

      expect(result.requiredError, error);
      expect(backendSession.setCredentialsCalls, isEmpty);
      expect(await storage.getJsonMap(savedKey), isNull);
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
    });

    test('signs out when an establishing gate fails after a successful sign-in', () async {
      final repo = buildRepo();
      await repo.initialize([gate(work: () async => throw AppError('boom'))]);
      api.signInResult = Result.value(response);

      final result = await repo.signIn(const SignInRequest(username: 'ada', password: 'secret'));

      expect(result.isValue, isTrue);
      expect(backendSession.setCredentialsCalls, [(token: 'access', refreshToken: 'refresh', userId: '4'), null]);
      expect(await storage.getJsonMap(savedKey), isNull);
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
    });

    test('does not revive signedIn when sign-out happens during establish', () async {
      final gateStarted = Completer<void>();
      final releaseGate = Completer<void>();
      final repo = buildRepo();
      await repo.initialize([
        gate(
          work: () async {
            gateStarted.complete();
            await releaseGate.future;
          },
        ),
      ]);
      api.signInResult = Result.value(response);

      final signIn = repo.signIn(const SignInRequest(username: 'ada', password: 'secret'));
      await gateStarted.future;

      await repo.signOut();
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());

      releaseGate.complete();
      await signIn;
      await pumpEventQueue();

      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
      expect(await storage.getJsonMap(savedKey), isNull);
      expect(backendSession.setCredentialsCalls.last, isNull);
    });

    test('a newer sign-in supersedes an in-flight establish', () async {
      final firstStarted = Completer<void>();
      final releaseFirst = Completer<void>();
      var gateCalls = 0;
      final repo = buildRepo();
      await repo.initialize([
        gate(
          work: () async {
            gateCalls += 1;
            if (gateCalls == 1) {
              firstStarted.complete();
              await releaseFirst.future;
            }
          },
        ),
      ]);

      const second = SignInResponseDto(username: 'bob', token: 'access2', refreshToken: 'refresh2', userId: '5');
      api.signInResult = Result.value(response);
      final firstSignIn = repo.signIn(const SignInRequest(username: 'ada', password: 'secret'));
      await firstStarted.future;

      api.signInResult = Result.value(second);
      final secondResult = await repo.signIn(const SignInRequest(username: 'bob', password: 'other'));
      expect(secondResult.isValue, isTrue);
      expect(await lastSession(repo), isA<AuthSessionSignedIn>().having((s) => s.userId, 'userId', '5'));

      releaseFirst.complete();
      await firstSignIn;
      await pumpEventQueue();

      expect(await lastSession(repo), isA<AuthSessionSignedIn>().having((s) => s.userId, 'userId', '5'));
      expect(await storage.getJsonMap(savedKey), {'userId': '5', 'token': 'access2', 'refreshToken': 'refresh2'});
      expect(backendSession.credentials.value?.userId, '5');
    });
  });

  test('signUp maps the request and establishes the session', () async {
    final repo = buildRepo();
    await repo.initialize([gate()]);
    api.signUpResult = Result.value(response);

    final result = await repo.signUp(const SignUpRequest(username: 'ada', password: 'secret'));

    expect(result.isValue, isTrue);
    expect(api.signUpRequests.single.username, 'ada');
    expect(api.signUpRequests.single.password, 'secret');
    expect(backendSession.setCredentialsCalls.single?.userId, '4');
    expect(await lastSession(repo), isA<AuthSessionSignedIn>().having((s) => s.userId, 'userId', '4'));
  });

  group('credentials hint', () {
    test('maps the dto', () async {
      api.credentialsHintResult = Result.value(const CredentialsHintDto(username: 'ada', password: 'secret'));
      final repo = buildRepo();

      final result = await repo.getCredentialsHint();

      expect(result.requiredValue, const CredentialsHint(username: 'ada', password: 'secret'));
      expect(api.credentialsHintCalls, 1);
    });

    test('returns an API error', () async {
      api.credentialsHintResult = Result.error(AppError('offline'));
      final repo = buildRepo();

      final result = await repo.getCredentialsHint();

      expect(result.requiredError, AppError('Unable to get credentials hint: offline'));
      expect(api.credentialsHintCalls, 1);
    });
  });

  group('restore', () {
    test('signed out when nothing is stored', () async {
      final repo = buildRepo();

      await repo.initialize([gate()]);

      expect(backendSession.setCredentialsCalls, isEmpty);
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
    });

    test('restores saved credentials onto the client', () async {
      await storage.setJson(
        savedKey,
        const SavedCredentialsDto(userId: '9', token: 'saved', refreshToken: 'r').toJson(),
      );
      final repo = buildRepo();

      await repo.initialize([gate()]);

      expect(backendSession.setCredentialsCalls, [(token: 'saved', refreshToken: 'r', userId: '9')]);
      expect(await lastSession(repo), isA<AuthSessionSignedIn>().having((s) => s.userId, 'userId', '9'));
    });

    test('treats an empty token as signed out', () async {
      await storage.setJson(savedKey, const SavedCredentialsDto(userId: '9', token: '').toJson());
      final repo = buildRepo();

      await repo.initialize([gate()]);

      expect(backendSession.setCredentialsCalls, isEmpty);
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
    });

    test('treats corrupt stored json as signed out', () async {
      await storage.setJson(savedKey, {'userId': 9});
      final repo = buildRepo();

      await repo.initialize([gate()]);

      expect(backendSession.setCredentialsCalls, isEmpty);
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
    });
  });

  group('session lifetime', () {
    test('an unauthenticated error signs the session out', () async {
      await storage.setJson(
        savedKey,
        const SavedCredentialsDto(userId: '9', token: 'saved', refreshToken: 'r').toJson(),
      );
      final repo = buildRepo();
      await repo.initialize([gate()]);

      backendSession.emitError(AppError.unauthenticated('expired'));
      await pumpEventQueue();

      expect(backendSession.setCredentialsCalls.last, isNull);
      expect(await storage.getJsonMap(savedKey), isNull);
      expect(await lastSession(repo), isA<AuthSessionSignedOut>());
    });

    test('persists refreshed credentials', () async {
      final repo = buildRepo();
      await repo.initialize([gate()]);

      backendSession.setCredentials((token: 'next', refreshToken: 'next-r', userId: '4'));
      await pumpEventQueue();

      expect(await storage.getJsonMap(savedKey), {'userId': '4', 'token': 'next', 'refreshToken': 'next-r'});
    });
  });
}
