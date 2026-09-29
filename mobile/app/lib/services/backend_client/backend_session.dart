import 'package:flutter/foundation.dart';

import 'package:app/di/di.dart';
import 'package:core/core.dart';

import 'api_client/dtos/dtos.dart';

typedef BackendCredentials = ({
  String token,
  String refreshToken,
  String userId, // Not required for the API; demo of external data on the session
});

typedef RefreshCredentials = FutureResult<SignInResponseDto> Function(String refreshToken);

/// Live backend credentials shared by HTTP and realtime transports.
///
/// Not [AuthSession] (UI/domain FSM) and not SecureStorage (Auth owns persistence).
/// [ApiClient] attaches [RefreshCredentials] so refresh reuses the HTTP stack.
@LazySingleton()
class BackendSession {
  final _errorSubject = PublishSubject<MyError>();
  final _credentialsSubject = BehaviorSubject<BackendCredentials?>.seeded(null);

  RefreshCredentials? _refreshCredentials;
  FutureResult<void>? _refreshing;

  /// Fatal errors surface to Auth.
  Stream<MyError> get errors => _errorSubject.stream;

  ValueStream<BackendCredentials?> get credentials => _credentialsSubject;

  /// Set credentials from the API and from storage.
  void setCredentials(BackendCredentials? credentials) => _credentialsSubject.add(credentials);

  /// Wired by [ApiClient] so refresh uses the same HTTP stack.
  void attachRefreshCredentials(RefreshCredentials refresh) => _refreshCredentials = refresh;

  @visibleForTesting
  void emitError(MyError error) => _errorSubject.add(error);

  @visibleForTesting
  Future<void> dispose() async {
    await _errorSubject.close();
    await _credentialsSubject.close();
  }

  FutureResult<void> refreshSession() => _refreshToken();

  FutureResult<void> _refreshToken() {
    final inFlight = _refreshing;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _refreshTokenOnce();
    _refreshing = future;
    return future.whenComplete(() {
      if (identical(_refreshing, future)) {
        _refreshing = null;
      }
    });
  }

  FutureResult<void> _refreshTokenOnce() async {
    final refresh = _refreshCredentials;
    if (refresh == null) {
      assert(false, 'ApiClient must attachRefreshCredentials before refreshSession');
      return Result.error(_refuseRefresh(MyError.unauthorized('Not authenticated')));
    }

    final credentials = _credentialsSubject.value;
    final token = credentials?.refreshToken ?? '';
    if (credentials == null || token.isEmpty) {
      return Result.error(_refuseRefresh(MyError.unauthorized('Not authenticated')));
    }

    final result = await refresh(token);
    if (result.isError) {
      return Result.error(_refuseRefresh(result.requiredError));
    }

    // Sign-out or a newer sign-in replaced this refresh token while the call was in flight.
    // Drop the response so it cannot resurrect or overwrite that session, and do not emit:
    // auth already moved on.
    if (_credentialsSubject.value?.refreshToken != token) {
      return Result.error(MyError.unauthorized('Not authenticated'));
    }

    final dto = result.requiredValue;
    setCredentials((token: dto.token, refreshToken: dto.refreshToken, userId: dto.userId));
    return Result.value(null);
  }

  /// A refused refresh is reported once, on the shared attempt. Offline and other failures stay quiet.
  MyError _refuseRefresh(MyError error) {
    if (error.type case .unauthorized || .tokenExpired || .invalidCredentials) {
      final fatal = MyError.unauthorized(error.message);
      _errorSubject.add(fatal);
      return fatal;
    }
    return error;
  }
}
