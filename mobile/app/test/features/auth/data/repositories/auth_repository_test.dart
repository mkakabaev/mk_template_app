import 'package:flutter_test/flutter_test.dart';
import 'package:mk_kit/mk_kit.dart' hide isEmpty;

import 'package:app/features/auth/data/dtos/saved_credentials_dto.dart';
import 'package:app/features/auth/data/repositories/auth_repository+impl.dart';
import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/auth/domain/entities/auth_session_gate.dart';
import 'package:app/features/auth/domain/entities/credentials_hint.dart';
import 'package:app/features/auth/domain/entities/sign_in_request.dart';
import 'package:app/features/auth/domain/entities/sign_up_request.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/secure_storage/secure_storage.dart';
import 'package:core/core.dart';

import '../../../../support/fakes/api_client_fake.dart';
import '../../../../support/fakes/backend_session_fake.dart';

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
    return AuthSessionGate(key: 'user_info', label: 'Fetching user info', work: work ?? () => Future.value());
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
      api.signInResult = Result.error(AppError.invalidCredentials('nope'));

      final result = await repo.signIn(const SignInRequest(username: 'ada', password: 'wrong'));

      expect(result.requiredError, AppError.invalidCredentials('nope'));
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
    test('an unauthorized error signs the session out', () async {
      await storage.setJson(
        savedKey,
        const SavedCredentialsDto(userId: '9', token: 'saved', refreshToken: 'r').toJson(),
      );
      final repo = buildRepo();
      await repo.initialize([gate()]);

      backendSession.emitError(AppError.unauthorized('expired'));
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
