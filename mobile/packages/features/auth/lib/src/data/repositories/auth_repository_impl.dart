import 'dart:async';

import 'package:app_storage/app_storage.dart';
import 'package:backend_client/backend_client.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:mk_kit/mk_kit.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_session_gate.dart';
import '../../domain/entities/credentials_hint.dart';
import '../../domain/entities/sign_in_request.dart';
import '../../domain/entities/sign_up_request.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dtos/saved_credentials_dto.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl with Loggable, DescriptionProvider implements AuthRepository {
  final ApiClient _apiClient;
  final BackendSession _backendSession;
  final SecureStorage _secureStorage;
  final _disposeBag = DisposeBag();
  final _sessionSubject = BehaviorSubject<AuthSession>.seeded(const AuthSession.initial());
  List<AuthSessionGate> _gates = const [];
  var _initialized = false;

  /// Last credentials this repository published. A different value on [BackendSession.credentials] is a token refresh.
  BackendCredentials? _publishedCredentials;

  /// In-flight establish; cancelled by [signOut] or replaced by a newer sign-in/sign-up.
  _SessionEstablisher? _activeEstablisher;

  @override
  Tags get logTags => const Tags('AuthRepositoryImpl');

  @override
  ValueStream<AuthSession> get authSession => _sessionSubject;

  AuthRepositoryImpl(this._apiClient, this._backendSession, this._secureStorage) {
    // Auto sign-out on session-ending.
    _disposeBag.subscriptions <<
        _backendSession.errors.listen((error) {
          if (error.isType(.unauthenticated)) {
            unawaited(signOut());
          }
        });

    // Token refresh updates credentials from inside BackendSession.
    // Sign-in, restore, and sign-out publish first, so they do not land here.
    _disposeBag.subscriptions <<
        _backendSession.credentials.listen((credentials) {
          if (credentials == null) {
            return;
          }
          unawaited(_setCredentials(credentials, sendToBackend: false));
        });

    // Session restore is deferred until initialize() — bootstrap provides establishing gates first, then calls it.
  }

  // ------------------------------------------------------------------------------------------------
  // Public API

  @override
  Future<void> initialize(List<AuthSessionGate> establishingGates) async {
    assert(!_initialized, 'initialize() must be called only once');
    assert(establishingGates.isNotEmpty, 'At least one establishing gate is required');
    _initialized = true;
    _gates = List.unmodifiable(establishingGates);

    final credentials = await loadCredentials();
    if (credentials == null) {
      _sessionSubject.add(const AuthSession.signedOut());
      return;
    }

    await _setCredentials(credentials, saveToStorage: false);
    await _establishWithGates(userId: credentials.userId);
  }

  @override
  Future<void> signOut() async {
    final current = _sessionSubject.value;
    if (!current.isSignedIn && !current.isEstablishing) {
      return;
    }

    _activeEstablisher?.cancel();
    await _setCredentials(null);
    _sessionSubject.add(const AuthSession.signedOut());
  }

  @override
  FutureResult<void> signIn(SignInRequest request) async {
    assert(_initialized, 'initialize() must be called before signIn()');

    final result = await _apiClient.signIn(.new(username: request.username, password: request.password));

    if (result.isValue) {
      await _establishSession(result.requiredValue);
    }

    return result.asVoid;
  }

  @override
  FutureResult<void> signUp(SignUpRequest request) async {
    assert(_initialized, 'initialize() must be called before signUp()');

    final result = await _apiClient.signUp(.new(username: request.username, password: request.password));

    if (result.isValue) {
      await _establishSession(result.requiredValue);
    }

    return result.asVoid;
  }

  @override
  FutureResult<CredentialsHint> getCredentialsHint() async {
    final result = await _apiClient.getCredentialsHint();
    if (result.isError) {
      return Result.error(AppError("Unable to get credentials hint: ${result.requiredError}"));
    }
    final dto = result.requiredValue;
    return Result.value(CredentialsHint(username: dto.username, password: dto.password));
  }

  // ------------------------------------------------------------------------------------------------
  // Private

  Future<void> _setCredentials(
    BackendCredentials? credentials, {
    bool sendToBackend = true,
    bool saveToStorage = true,
  }) async {
    if (credentials == _publishedCredentials) {
      return;
    }

    _publishedCredentials = credentials;
    if (sendToBackend) {
      _backendSession.setCredentials(credentials);
    }

    if (saveToStorage) {
      await saveCredentials(credentials);
    }
  }

  Future<void> _establishSession(SignInResponseDto dto) async {
    await _setCredentials((token: dto.token, refreshToken: dto.refreshToken, userId: dto.userId));
    await _establishWithGates(userId: dto.userId);
  }

  Future<void> _establishWithGates({required String userId}) async {
    assert(_gates.isNotEmpty, 'Establishing gates were not provided — call initialize() first');

    _activeEstablisher?.cancel();
    final run = _activeEstablisher = _SessionEstablisher(gates: _gates);

    final outcome = await run.run(
      onProgress: (steps) => _sessionSubject.add(AuthSession.establishing(steps, userId)),
      onGateFailed: (key, error) => log('Establishing gate "$key" failed', error: error),
    );

    if (!identical(_activeEstablisher, run)) {
      return;
    }
    _activeEstablisher = null;

    switch (outcome) {
      case .cancelled:
        break;
      case .failed:
        log('Session establishing failed — signing out');
        await _setCredentials(null);
        _sessionSubject.addDistinct(const AuthSession.signedOut());
      case .succeeded:
        _sessionSubject.addDistinct(AuthSession.signedIn(userId));
    }
  }
}

// ------------------------------------------------------------------------------------------------
// Secure storage extension

extension on AuthRepositoryImpl {
  static const _savedCredentialsStoredKey = 'auth';

  Future<void> saveCredentials(BackendCredentials? credentials) async {
    final c = credentials == null
        ? null
        : SavedCredentialsDto(
            userId: credentials.userId,
            token: credentials.token,
            refreshToken: credentials.refreshToken,
          );

    await _secureStorage.setJson(_savedCredentialsStoredKey, c?.toJson());
  }

  Future<BackendCredentials?> loadCredentials() async {
    try {
      final map = await _secureStorage.getJsonMap(_savedCredentialsStoredKey);
      if (map != null) {
        final credentials = SavedCredentialsDto.fromJson(map);
        if (credentials.token.isNotEmpty) {
          return (token: credentials.token, refreshToken: credentials.refreshToken, userId: credentials.userId);
        }
      }
    } catch (e) {
      log("Failed to load saved credentials", error: e);
    }
    return null;
  }
}

// ------------------------------------------------------------------------------------------------
// One establishing attempt — cancel drops the whole run; progress emits become no-ops.

enum _EstablishOutcome { cancelled, failed, succeeded }

final class _SessionEstablisher {
  final List<AuthSessionGate> gates;
  var _cancelled = false;

  _SessionEstablisher({required this.gates});

  void cancel() {
    _cancelled = true;
  }

  Future<_EstablishOutcome> run({
    required void Function(List<AuthSessionEstablishingStep> steps) onProgress,
    required void Function(String key, Object error) onGateFailed,
  }) async {
    final Map<String, AuthSessionEstablishingStatus> statuses = {for (final g in gates) g.key: .pending};

    void emitProgress() {
      if (_cancelled) {
        return;
      }
      onProgress([
        for (final g in gates) AuthSessionEstablishingStep(key: g.key, label: g.label, status: statuses[g.key]!),
      ]);
    }

    emitProgress();
    var anyFailed = false;
    await Future.wait(
      gates.map((gate) async {
        statuses[gate.key] = .inProgress;
        emitProgress();
        try {
          await gate.work();
          statuses[gate.key] = .done;
        } catch (e) {
          onGateFailed(gate.key, e);
          statuses[gate.key] = .failed;
          anyFailed = true;
        }
        emitProgress();
      }),
    );

    if (_cancelled) {
      return .cancelled;
    }
    if (anyFailed) {
      return .failed;
    }
    return .succeeded;
  }
}
