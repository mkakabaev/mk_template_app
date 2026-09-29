import 'dart:async';

import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/backend_client/backend_session.dart';
import 'package:app/services/secure_storage/secure_storage.dart';
import 'package:core/core.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_session_gate.dart';
import '../../domain/entities/credentials_hint.dart';
import '../../domain/entities/sign_in_request.dart';
import '../../domain/entities/sign_up_request.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dtos/saved_credentials_dto.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl with LoggerObject, DescriptionProvider implements AuthRepository {
  final ApiClient _apiClient;
  final BackendSession _backendSession;
  final SecureStorage _secureStorage;
  final _disposeBag = DisposeBag();
  final _sessionSubject = BehaviorSubject<AuthSession>.seeded(const AuthSession.initial());

  @override
  String get logName => 'AuthRepositoryImpl';

  // Set once via initialize(); reused by every subsequent signIn().
  List<AuthSessionGate> _gates = const [];
  var _initialized = false;

  /// Last credentials this repository published. A different value on [BackendSession.credentials] is a token refresh.
  BackendCredentials? _publishedCredentials;

  AuthRepositoryImpl(this._apiClient, this._backendSession, this._secureStorage) {
    // Auto sign-out on session-ending unauthorized (refused refresh).
    _disposeBag.subscriptions <<
        _backendSession.errors.listen((error) {
          if (error.type == MyErrorType.unauthorized) {
            unawaited(signOut());
          }
        });

    // Token refresh updates credentials from inside BackendSession. Sign-in, restore, and sign-out publish first, so they do not land here.
    _disposeBag.subscriptions <<
        _backendSession.credentials.listen((credentials) {
          if (credentials == null || credentials == _publishedCredentials) {
            return;
          }
          _publishedCredentials = credentials;
          unawaited(
            saveCredentials(
              SavedCredentialsDto(
                userId: credentials.userId,
                token: credentials.token,
                refreshToken: credentials.refreshToken,
              ),
            ),
          );
        });

    // Session restore is deferred until initialize() — bootstrap provides establishing gates first, then calls it.
  }

  // ------------------------------------------------------------------------------------------------
  // Startup

  @override
  Future<void> initialize(List<AuthSessionGate> establishingGates) async {
    assert(!_initialized, 'initialize() must be called only once');
    assert(establishingGates.isNotEmpty, 'At least one establishing gate is required');
    _initialized = true;
    _gates = List.unmodifiable(establishingGates);
    await _restoreFromSavedCredentials();
  }

  Future<void> _restoreFromSavedCredentials() async {
    final credentials = await loadCredentials();

    if (credentials == null) {
      _sessionSubject.add(const AuthSession.signedOut());
      return;
    }

    _publishCredentials((token: credentials.token, refreshToken: credentials.refreshToken, userId: credentials.userId));
    await _runGates(userId: credentials.userId);
  }

  // Runs all gates in parallel, emitting step-level progress into the session
  // stream. Advances to signedIn when all succeed; signs out on any failure.
  Future<void> _runGates({required String userId}) async {
    assert(_gates.isNotEmpty, 'Establishing gates were not provided — call initialize() first');

    final Map<String, AuthSessionEstablishingStatus> statuses = {for (final g in _gates) g.key: .pending};

    void emitProgress() {
      final steps = _gates
          .map((g) => AuthSessionEstablishingStep(key: g.key, label: g.label, status: statuses[g.key]!))
          .toList();
      _sessionSubject.add(AuthSession.establishing(steps, userId));
    }

    emitProgress();

    var anyFailed = false;

    await Future.wait(
      _gates.map((gate) async {
        statuses[gate.key] = .inProgress;
        emitProgress();
        try {
          await gate.work();
          statuses[gate.key] = .done;
        } catch (e) {
          log('Establishing gate "${gate.key}" failed', error: e);
          statuses[gate.key] = .failed;
          anyFailed = true;
        }
        emitProgress();
      }),
    );

    if (anyFailed) {
      log('Session establishing failed — signing out');
      await saveCredentials(null);
      _publishCredentials(null);
      _sessionSubject.add(const AuthSession.signedOut());
    } else {
      _sessionSubject.add(AuthSession.signedIn(userId));
    }
  }

  // ------------------------------------------------------------------------------------------------
  // Public API

  @override
  ValueStream<AuthSession> get authSession => _sessionSubject;

  @override
  Future<void> signOut() async {
    final current = _sessionSubject.value;
    if (!current.isSignedIn && !current.isEstablishing) {
      return;
    }

    await saveCredentials(null);
    _publishCredentials(null);
    _sessionSubject.add(const AuthSession.signedOut());
  }

  @override
  FutureResult<void> signIn(SignInRequest request) async {
    assert(_initialized, 'initialize() must be called before signIn()');

    final result = await _apiClient.signIn(SignInRequestDto(username: request.username, password: request.password));

    if (result.isValue) {
      await _establishSession(result.requiredValue);
    }

    return result.asVoid;
  }

  @override
  FutureResult<void> signUp(SignUpRequest request) async {
    assert(_initialized, 'initialize() must be called before signUp()');

    final result = await _apiClient.signUp(SignUpRequestDto(username: request.username, password: request.password));

    if (result.isValue) {
      await _establishSession(result.requiredValue);
    }

    return result.asVoid;
  }

  void _publishCredentials(BackendCredentials? credentials) {
    _publishedCredentials = credentials;
    _backendSession.setCredentials(credentials);
  }

  Future<void> _establishSession(SignInResponseDto dto) async {
    _publishCredentials((token: dto.token, refreshToken: dto.refreshToken, userId: dto.userId));
    await saveCredentials(SavedCredentialsDto(userId: dto.userId, token: dto.token, refreshToken: dto.refreshToken));
    await _runGates(userId: dto.userId);
  }

  @override
  FutureResult<CredentialsHint> getCredentialsHint() async {
    final result = await _apiClient.getCredentialsHint();
    if (result.isError) {
      return Result.error(MyError("Unable to get credentials hint: ${result.requiredError}"));
    }
    final dto = result.requiredValue;
    return Result.value(CredentialsHint(username: dto.username, password: dto.password));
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
