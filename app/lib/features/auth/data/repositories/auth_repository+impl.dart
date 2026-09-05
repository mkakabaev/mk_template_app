import 'dart:async';

import 'package:core/core.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/services/api_client/api_client.dart';
import 'package:app/services/secure_storage/secure_storage.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/credentials_hint.dart';
import '../../domain/entities/sign_in_request.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dtos/saved_credentials_dto.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl with LoggerObject, DescriptionProvider implements AuthRepository {
  final ApiClient _publicApi;
  final AuthorizedApiClient _authorizedApi;
  final SecureStorage _secureStorage;
  final _disposeBag = DisposeBag();
  final _sessionSubject = BehaviorSubject<AuthSession>.seeded(const AuthSession.initial());

  // Set once via initialize(); reused by every subsequent signIn().
  List<AuthSessionGate> _gates = const [];
  var _initialized = false;

  AuthRepositoryImpl(this._publicApi, this._authorizedApi, this._secureStorage) {
    // Auto sign-out on 401
    _disposeBag.subscriptions <<
        _authorizedApi.errors.listen((error) {
          if (error.type == MyErrorType.unauthorized) {
            unawaited(signOut());
          }
        });

    // Persist refreshed tokens
    _disposeBag.subscriptions <<
        _authorizedApi.refreshedCredentials.listen(
          (c) => unawaited(saveCredentials(SavedCredentialsDto(userId: c.userId, token: c.token))),
        );

    // Session restore is deferred until initialize() — bootstrap provides establishing gates first, then calls it.
  }

  // ------------------------------------------------------------------------------------------------
  // Startup

  @override
  Future<AuthSession> initialize(List<AuthSessionGate> establishingGates) async {
    assert(!_initialized, 'initialize() must be called only once');
    assert(establishingGates.isNotEmpty, 'At least one establishing gate is required');
    _initialized = true;
    _gates = List.unmodifiable(establishingGates);
    await _restoreFromSavedCredentials();
    return _sessionSubject.value;
  }

  Future<void> _restoreFromSavedCredentials() async {
    final credentials = await loadCredentials();

    if (credentials == null) {
      _sessionSubject.add(const AuthSession.signedOut());
      return;
    }

    _authorizedApi.setCredentials((token: credentials.token, userId: credentials.userId));
    await _runGates();
  }

  // Runs all gates in parallel, emitting step-level progress into the session
  // stream. Advances to signedIn when all succeed; signs out on any failure.
  Future<void> _runGates() async {
    assert(_gates.isNotEmpty, 'Establishing gates were not provided — call initialize() first');

    final statuses = {for (final g in _gates) g.key: GateStatus.pending};

    void emitProgress() {
      final steps = _gates.map((g) => AuthSessionStep(key: g.key, label: g.label, status: statuses[g.key]!)).toList();
      _sessionSubject.add(AuthSession.establishing(steps));
    }

    emitProgress();

    var anyFailed = false;

    await Future.wait(
      _gates.map((gate) async {
        statuses[gate.key] = GateStatus.inProgress;
        emitProgress();
        try {
          await gate.work();
          statuses[gate.key] = GateStatus.done;
        } catch (e) {
          log('Establishing gate "${gate.key}" failed', error: e);
          statuses[gate.key] = GateStatus.failed;
          anyFailed = true;
        }
        emitProgress();
      }),
    );

    if (anyFailed) {
      log('Session establishing failed — signing out');
      await saveCredentials(null);
      _authorizedApi.setCredentials(null);
      _sessionSubject.add(const AuthSession.signedOut());
    } else {
      _sessionSubject.add(const AuthSession.signedIn());
    }
  }

  // ------------------------------------------------------------------------------------------------
  // Public API

  @override
  Stream<AuthSession> get authSession => _sessionSubject.stream;

  @override
  Future<void> signOut() async {
    final current = _sessionSubject.value;
    if (!current.isSignedIn && !current.isEstablishing) return;

    await saveCredentials(null);
    _authorizedApi.setCredentials(null);
    _sessionSubject.add(const AuthSession.signedOut());
  }

  @override
  FutureResult<void> signIn(SignInRequest request) async {
    assert(_initialized, 'initialize() must be called before signIn()');

    final result = await _publicApi.signIn(
      SignInRequestDto(username: request.username, password: request.password, expirationInMinutes: 60 * 24 * 30),
    );

    if (result.isValue) {
      var signInDto = result.requiredValue;

      _authorizedApi.setCredentials((token: signInDto.token, userId: signInDto.userId));
      await saveCredentials(SavedCredentialsDto(userId: signInDto.userId, token: signInDto.token));

      await _runGates();
    }

    return result.asVoid;
  }

  // ------------------------------------------------------------------------------------------------
  // Credentials hint (simple 10s cache, just as a demonstration)

  final _credentialsHintCache = AsyncCache<Result<CredentialsHint?>>(const Duration(seconds: 10));

  @override
  FutureResult<CredentialsHint?> getCredentialsHint() async {
    final result = await _credentialsHintCache.fetch(() async {
      final user = await _publicApi.getRandomUser();
      return user.map((dto) => dto == null ? null : CredentialsHint(username: dto.username, password: dto.password));
    });
    if (result.asValue?.value == null) {
      _credentialsHintCache.invalidate();
    }
    return result;
  }
}

// ------------------------------------------------------------------------------------------------
// Secure storage extension

extension on AuthRepositoryImpl {
  static const _savedCredentialsStoredKey = 'auth';

  Future<void> saveCredentials(SavedCredentialsDto? credentials) async {
    await _secureStorage.setJson(_savedCredentialsStoredKey, credentials?.toJson());
  }

  Future<SavedCredentialsDto?> loadCredentials() async {
    try {
      final map = await _secureStorage.getJsonMap(_savedCredentialsStoredKey);
      if (map != null) {
        final credentials = SavedCredentialsDto.fromJson(map);
        if (credentials.token.isNotEmpty) {
          return credentials;
        }
      }
    } catch (e) {
      log("Failed to load saved credentials", error: e);
    }
    return null;
  }
}
